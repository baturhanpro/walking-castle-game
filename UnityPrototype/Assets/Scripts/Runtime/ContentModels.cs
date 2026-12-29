using System;
using System.Collections.Generic;

namespace WalkingCastle.VerticalSlice
{
    [Serializable]
    public sealed class StoryCatalog
    {
        public StoryBeatDefinition[] storyBeats;
    }

    [Serializable]
    public sealed class StoryBeatDefinition
    {
        public string id;
        public bool initiallyUnlocked;
        public string dialogueKey;
        public string objectiveKey;
        public string puzzleId;
        public string[] prerequisiteEventIds;
    }

    [Serializable]
    public sealed class PuzzleCatalog
    {
        public PuzzleDefinition[] puzzles;
    }

    [Serializable]
    public sealed class PuzzleDefinition
    {
        public string id;
        public string titleKey;
        public string instructionsKey;
        public string prerequisiteStoryBeatId;
        public string completionEventId;
        public string goalItemId;
        public string[] initialBoardItemIds;
        public MergeRule[] mergeRules;
        public RewardDefinition reward;
    }

    [Serializable]
    public sealed class MergeRule
    {
        public string inputA;
        public string inputB;
        public string result;
    }

    [Serializable]
    public sealed class RewardDefinition
    {
        public string currencyId;
        public int amount;
    }

    [Serializable]
    public sealed class LocalizationCatalog
    {
        public LocalizationEntry[] entries;
    }

    [Serializable]
    public sealed class LocalizationEntry
    {
        public string key;
        public string tr;
        public string en;
    }

    [Serializable]
    public sealed class PuzzleCompletionEvent
    {
        public string eventId;
        public string puzzleId;

        public PuzzleCompletionEvent(string stableEventId, string completedPuzzleId)
        {
            eventId = stableEventId;
            puzzleId = completedPuzzleId;
        }
    }

    [Serializable]
    public sealed class ProgressionState
    {
        public string[] unlockedStoryBeatIds = new string[0];
        public string[] completedPuzzleIds = new string[0];
        public string[] processedEventIds = new string[0];
        public RewardBalance[] rewardBalances = new RewardBalance[0];
    }

    [Serializable]
    public sealed class RewardBalance
    {
        public string currencyId;
        public int amount;
    }

    public interface IProgressStore
    {
        ProgressionState Load();
        void Save(ProgressionState state);
        void Clear();
    }

    public static class ContentValidator
    {
        public static void Validate(StoryCatalog stories, PuzzleCatalog puzzles, LocalizationCatalog localization)
        {
            if (stories == null || stories.storyBeats == null || stories.storyBeats.Length == 0)
                throw new InvalidOperationException("Story catalog must contain at least one beat.");
            if (puzzles == null || puzzles.puzzles == null || puzzles.puzzles.Length == 0)
                throw new InvalidOperationException("Puzzle catalog must contain at least one puzzle.");
            if (localization == null || localization.entries == null)
                throw new InvalidOperationException("Localization catalog is missing its entries array.");

            var storyIds = new HashSet<string>();
            var hasInitialStoryBeat = false;
            foreach (var beat in stories.storyBeats)
            {
                RequireId(beat == null ? null : beat.id, "story beat");
                if (!storyIds.Add(beat.id))
                    throw new InvalidOperationException("Duplicate story beat ID: " + beat.id);
                hasInitialStoryBeat |= beat.initiallyUnlocked;
            }
            if (!hasInitialStoryBeat)
                throw new InvalidOperationException("Story catalog must contain an initially unlocked beat.");

            var puzzleIds = new HashSet<string>();
            var eventIds = new HashSet<string>();
            foreach (var puzzle in puzzles.puzzles)
            {
                RequireId(puzzle == null ? null : puzzle.id, "puzzle");
                RequireId(puzzle.completionEventId, "completion event");
                RequireId(puzzle.goalItemId, "goal item");
                if (!puzzleIds.Add(puzzle.id))
                    throw new InvalidOperationException("Duplicate puzzle ID: " + puzzle.id);
                if (!eventIds.Add(puzzle.completionEventId))
                    throw new InvalidOperationException("Duplicate completion event ID: " + puzzle.completionEventId);
                if (!storyIds.Contains(puzzle.prerequisiteStoryBeatId))
                    throw new InvalidOperationException("Puzzle references unknown prerequisite story beat: " + puzzle.id);
                if (puzzle.initialBoardItemIds == null || puzzle.initialBoardItemIds.Length < 2)
                    throw new InvalidOperationException("Puzzle needs at least two board cells: " + puzzle.id);
                if (puzzle.mergeRules == null || puzzle.mergeRules.Length == 0)
                    throw new InvalidOperationException("Puzzle needs at least one merge rule: " + puzzle.id);
                if (puzzle.reward == null || string.IsNullOrWhiteSpace(puzzle.reward.currencyId) || puzzle.reward.amount < 0)
                    throw new InvalidOperationException("Puzzle reward is invalid: " + puzzle.id);
                RequireId(puzzle.titleKey, "puzzle title localization key");
                RequireId(puzzle.instructionsKey, "puzzle instructions localization key");

                foreach (var rule in puzzle.mergeRules)
                {
                    if (rule == null || string.IsNullOrWhiteSpace(rule.inputA) ||
                        string.IsNullOrWhiteSpace(rule.inputB) || string.IsNullOrWhiteSpace(rule.result))
                        throw new InvalidOperationException("Puzzle has an incomplete merge rule: " + puzzle.id);
                }
            }

            var localizationKeys = new HashSet<string>();
            foreach (var entry in localization.entries)
            {
                RequireId(entry == null ? null : entry.key, "localization key");
                if (!localizationKeys.Add(entry.key))
                    throw new InvalidOperationException("Duplicate localization key: " + entry.key);
            }

            foreach (var beat in stories.storyBeats)
            {
                if (!string.IsNullOrEmpty(beat.puzzleId) && !puzzleIds.Contains(beat.puzzleId))
                    throw new InvalidOperationException("Story beat references unknown puzzle: " + beat.id);
                if (beat.prerequisiteEventIds == null)
                    throw new InvalidOperationException("Story beat must declare prerequisiteEventIds (use [] when none): " + beat.id);
                RequireLocalizationKey(localizationKeys, beat.dialogueKey, beat.id);
                RequireLocalizationKey(localizationKeys, beat.objectiveKey, beat.id);
                foreach (var eventId in beat.prerequisiteEventIds)
                {
                    if (!eventIds.Contains(eventId))
                        throw new InvalidOperationException("Story beat references unknown completion event: " + beat.id + " -> " + eventId);
                }
            }

            foreach (var puzzle in puzzles.puzzles)
            {
                RequireLocalizationKey(localizationKeys, puzzle.titleKey, puzzle.id);
                RequireLocalizationKey(localizationKeys, puzzle.instructionsKey, puzzle.id);
                RequireLocalizationKey(localizationKeys, puzzle.goalItemId, puzzle.id);
                RequireLocalizationKey(localizationKeys, puzzle.reward.currencyId, puzzle.id);
                foreach (var itemId in puzzle.initialBoardItemIds)
                {
                    if (!string.IsNullOrEmpty(itemId))
                        RequireLocalizationKey(localizationKeys, itemId, puzzle.id);
                }
                foreach (var rule in puzzle.mergeRules)
                {
                    RequireLocalizationKey(localizationKeys, rule.inputA, puzzle.id);
                    RequireLocalizationKey(localizationKeys, rule.inputB, puzzle.id);
                    RequireLocalizationKey(localizationKeys, rule.result, puzzle.id);
                }
            }
        }

        private static void RequireLocalizationKey(HashSet<string> keys, string key, string ownerId)
        {
            if (string.IsNullOrWhiteSpace(key) || !keys.Contains(key))
                throw new InvalidOperationException("Missing localization key '" + key + "' referenced by " + ownerId + ".");
        }

        private static void RequireId(string id, string kind)
        {
            if (string.IsNullOrWhiteSpace(id))
                throw new InvalidOperationException("Every " + kind + " needs a stable ID.");
        }
    }
}
