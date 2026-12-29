using System;
using System.Collections.Generic;

namespace WalkingCastle.VerticalSlice
{
    public sealed class ProgressionService
    {
        private readonly StoryCatalog stories;
        private readonly PuzzleCatalog puzzles;
        private readonly IProgressStore store;
        private ProgressionState state;

        public ProgressionService(StoryCatalog storyCatalog, PuzzleCatalog puzzleCatalog, IProgressStore progressStore)
        {
            if (storyCatalog == null || puzzleCatalog == null || progressStore == null)
                throw new ArgumentNullException("Progression requires content catalogs and a progress store.");

            stories = storyCatalog;
            puzzles = puzzleCatalog;
            store = progressStore;
            state = store.Load() ?? new ProgressionState();
            NormalizeState();
            AddInitialStoryBeats();
            store.Save(state);
        }

        public ProgressionState State { get { return state; } }

        public List<StoryBeatDefinition> GetUnlockedStoryBeats()
        {
            var result = new List<StoryBeatDefinition>();
            foreach (var beat in stories.storyBeats)
            {
                if (Contains(state.unlockedStoryBeatIds, beat.id))
                    result.Add(beat);
            }
            return result;
        }

        public PuzzleDefinition GetNextAvailablePuzzle()
        {
            foreach (var beat in stories.storyBeats)
            {
                if (!IsStoryBeatUnlocked(beat.id) || string.IsNullOrEmpty(beat.puzzleId))
                    continue;

                var puzzle = FindPuzzle(beat.puzzleId);
                if (puzzle != null && !IsPuzzleCompleted(puzzle.id) &&
                    IsStoryBeatUnlocked(puzzle.prerequisiteStoryBeatId))
                    return puzzle;
            }
            return null;
        }

        public bool IsStoryBeatUnlocked(string beatId)
        {
            return Contains(state.unlockedStoryBeatIds, beatId);
        }

        public bool IsPuzzleCompleted(string puzzleId)
        {
            return Contains(state.completedPuzzleIds, puzzleId);
        }

        public int GetRewardBalance(string currencyId)
        {
            foreach (var balance in state.rewardBalances)
            {
                if (balance.currencyId == currencyId)
                    return balance.amount;
            }
            return 0;
        }

        public bool ApplyCompletionEvent(PuzzleCompletionEvent completion)
        {
            if (completion == null)
                throw new ArgumentNullException("completion");
            if (Contains(state.processedEventIds, completion.eventId))
                return false;

            var puzzle = FindPuzzle(completion.puzzleId);
            if (puzzle == null || puzzle.completionEventId != completion.eventId)
                return false;
            if (!IsStoryBeatUnlocked(puzzle.prerequisiteStoryBeatId))
                return false;

            state.processedEventIds = AddUnique(state.processedEventIds, completion.eventId);
            state.completedPuzzleIds = AddUnique(state.completedPuzzleIds, puzzle.id);
            ApplyReward(puzzle.reward);
            UnlockEligibleStoryBeats();
            store.Save(state);
            return true;
        }

        public void ResetProgress()
        {
            state = new ProgressionState();
            NormalizeState();
            AddInitialStoryBeats();
            store.Save(state);
        }

        private void AddInitialStoryBeats()
        {
            foreach (var beat in stories.storyBeats)
            {
                if (beat.initiallyUnlocked && !Contains(state.unlockedStoryBeatIds, beat.id))
                    state.unlockedStoryBeatIds = AddUnique(state.unlockedStoryBeatIds, beat.id);
            }
        }

        private void UnlockEligibleStoryBeats()
        {
            foreach (var beat in stories.storyBeats)
            {
                if (Contains(state.unlockedStoryBeatIds, beat.id) || beat.prerequisiteEventIds.Length == 0)
                    continue;

                var allEventsProcessed = true;
                foreach (var eventId in beat.prerequisiteEventIds)
                {
                    if (!Contains(state.processedEventIds, eventId))
                    {
                        allEventsProcessed = false;
                        break;
                    }
                }

                if (allEventsProcessed)
                    state.unlockedStoryBeatIds = AddUnique(state.unlockedStoryBeatIds, beat.id);
            }
        }

        private void ApplyReward(RewardDefinition reward)
        {
            if (reward == null || reward.amount == 0)
                return;

            foreach (var balance in state.rewardBalances)
            {
                if (balance.currencyId == reward.currencyId)
                {
                    checked { balance.amount += reward.amount; }
                    return;
                }
            }

            var updated = new RewardBalance[state.rewardBalances.Length + 1];
            Array.Copy(state.rewardBalances, updated, state.rewardBalances.Length);
            updated[updated.Length - 1] = new RewardBalance { currencyId = reward.currencyId, amount = reward.amount };
            state.rewardBalances = updated;
        }

        private PuzzleDefinition FindPuzzle(string puzzleId)
        {
            foreach (var puzzle in puzzles.puzzles)
            {
                if (puzzle.id == puzzleId)
                    return puzzle;
            }
            return null;
        }

        private void NormalizeState()
        {
            if (state.unlockedStoryBeatIds == null) state.unlockedStoryBeatIds = new string[0];
            if (state.completedPuzzleIds == null) state.completedPuzzleIds = new string[0];
            if (state.processedEventIds == null) state.processedEventIds = new string[0];
            if (state.rewardBalances == null) state.rewardBalances = new RewardBalance[0];
        }

        private static bool Contains(string[] values, string value)
        {
            return !string.IsNullOrEmpty(value) && Array.IndexOf(values, value) >= 0;
        }

        private static string[] AddUnique(string[] values, string value)
        {
            if (Contains(values, value))
                return values;
            var updated = new string[values.Length + 1];
            Array.Copy(values, updated, values.Length);
            updated[updated.Length - 1] = value;
            return updated;
        }
    }
}
