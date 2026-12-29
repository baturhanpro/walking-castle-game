using NUnit.Framework;

namespace WalkingCastle.VerticalSlice.Tests
{
    public sealed class ProgressionFlowTests
    {
        private StoryCatalog stories;
        private PuzzleCatalog puzzles;
        private PuzzleDefinition puzzle;
        private MemoryProgressStore store;

        [SetUp]
        public void SetUp()
        {
            puzzle = new PuzzleDefinition
            {
                id = "puzzle.test",
                prerequisiteStoryBeatId = "story.start",
                completionEventId = "event.test.completed",
                goalItemId = "item.goal",
                initialBoardItemIds = new[] { "item.a", "item.a", "" },
                mergeRules = new[] { new MergeRule { inputA = "item.a", inputB = "item.a", result = "item.goal" } },
                reward = new RewardDefinition { currencyId = "currency.test", amount = 3 }
            };
            puzzles = new PuzzleCatalog { puzzles = new[] { puzzle } };
            stories = new StoryCatalog
            {
                storyBeats = new[]
                {
                    new StoryBeatDefinition { id = "story.start", initiallyUnlocked = true, prerequisiteEventIds = new string[0] },
                    new StoryBeatDefinition { id = "story.next", prerequisiteEventIds = new[] { puzzle.completionEventId } }
                }
            };
            store = new MemoryProgressStore();
        }

        [Test]
        public void MatchingPairEmitsOneStableCompletionEvent()
        {
            var session = new MergePuzzleSession(puzzle);
            session.SelectCell(0);
            session.SelectCell(1);

            PuzzleCompletionEvent completion;
            Assert.That(session.TryMergeSelected(out completion), Is.True);
            Assert.That(completion.eventId, Is.EqualTo("event.test.completed"));
            Assert.That(session.GetCell(0), Is.EqualTo("item.goal"));
            Assert.That(session.TryMergeSelected(out completion), Is.False);
            Assert.That(completion, Is.Null);
        }

        [Test]
        public void NonMatchingPairDoesNotMergeOrComplete()
        {
            puzzle.initialBoardItemIds = new[] { "item.a", "item.b", "item.a" };
            var session = new MergePuzzleSession(puzzle);
            session.SelectCell(0);
            session.SelectCell(1);

            PuzzleCompletionEvent completion;
            Assert.That(session.TryMergeSelected(out completion), Is.False);
            Assert.That(completion, Is.Null);
            Assert.That(session.GetCell(0), Is.EqualTo("item.a"));

            session.SelectCell(2);
            Assert.That(session.CanMerge, Is.True);
            Assert.That(session.TryMergeSelected(out completion), Is.True);
            Assert.That(completion.eventId, Is.EqualTo(puzzle.completionEventId));
        }

        [Test]
        public void CompletionUnlocksNextBeatAndGrantsRewardOnlyOnce()
        {
            var progression = new ProgressionService(stories, puzzles, store);
            var completion = new PuzzleCompletionEvent(puzzle.completionEventId, puzzle.id);

            Assert.That(progression.ApplyCompletionEvent(completion), Is.True);
            Assert.That(progression.IsStoryBeatUnlocked("story.next"), Is.True);
            Assert.That(progression.GetRewardBalance("currency.test"), Is.EqualTo(3));

            var reloadedProgression = new ProgressionService(stories, puzzles, store);
            Assert.That(reloadedProgression.IsStoryBeatUnlocked("story.next"), Is.True);
            Assert.That(reloadedProgression.ApplyCompletionEvent(completion), Is.False);
            Assert.That(reloadedProgression.GetRewardBalance("currency.test"), Is.EqualTo(3));
            Assert.That(progression.ApplyCompletionEvent(completion), Is.False);
            Assert.That(progression.GetRewardBalance("currency.test"), Is.EqualTo(3));
            Assert.That(store.SaveCount, Is.EqualTo(3));
        }

        [Test]
        public void CompletionBeforePrerequisiteBeatIsUnlockedIsRejected()
        {
            stories.storyBeats[0].initiallyUnlocked = false;
            var progression = new ProgressionService(stories, puzzles, store);

            Assert.That(progression.ApplyCompletionEvent(
                new PuzzleCompletionEvent(puzzle.completionEventId, puzzle.id)), Is.False);
            Assert.That(progression.GetRewardBalance("currency.test"), Is.EqualTo(0));
            Assert.That(progression.IsPuzzleCompleted(puzzle.id), Is.False);
        }

        [Test]
        public void ResetRestoresInitialBeatAndClearsCompletionAndReward()
        {
            var progression = new ProgressionService(stories, puzzles, store);
            progression.ApplyCompletionEvent(new PuzzleCompletionEvent(puzzle.completionEventId, puzzle.id));

            progression.ResetProgress();

            Assert.That(progression.IsStoryBeatUnlocked("story.start"), Is.True);
            Assert.That(progression.IsStoryBeatUnlocked("story.next"), Is.False);
            Assert.That(progression.IsPuzzleCompleted(puzzle.id), Is.False);
            Assert.That(progression.GetRewardBalance("currency.test"), Is.EqualTo(0));
        }

        [Test]
        public void FourPuzzleChapterUnlocksInOrderPersistsAndResets()
        {
            var chapterPuzzles = new[]
            {
                MakePuzzle("puzzle.one", "story.one", "event.one", "item.one", 3),
                MakePuzzle("puzzle.two", "story.two", "event.two", "item.two", 2),
                MakePuzzle("puzzle.three", "story.three", "event.three", "item.three", 4),
                MakePuzzle("puzzle.four", "story.four", "event.four", "item.four", 5)
            };
            var chapterStories = new StoryBeatDefinition[5];
            for (var index = 0; index < chapterPuzzles.Length; index++)
            {
                chapterStories[index] = new StoryBeatDefinition
                {
                    id = "story." + new[] { "one", "two", "three", "four" }[index],
                    initiallyUnlocked = index == 0,
                    puzzleId = chapterPuzzles[index].id,
                    prerequisiteEventIds = index == 0
                        ? new string[0]
                        : new[] { chapterPuzzles[index - 1].completionEventId }
                };
            }
            chapterStories[4] = new StoryBeatDefinition
            {
                id = "story.ending",
                prerequisiteEventIds = new[] { chapterPuzzles[3].completionEventId }
            };

            var chapterProgression = new ProgressionService(
                new StoryCatalog { storyBeats = chapterStories },
                new PuzzleCatalog { puzzles = chapterPuzzles },
                store);

            Assert.That(chapterProgression.GetNextAvailablePuzzle().id, Is.EqualTo("puzzle.one"));
            Assert.That(chapterProgression.ApplyCompletionEvent(
                new PuzzleCompletionEvent("event.two", "puzzle.two")), Is.False);

            for (var index = 0; index < chapterPuzzles.Length; index++)
            {
                Assert.That(chapterProgression.GetNextAvailablePuzzle().id, Is.EqualTo(chapterPuzzles[index].id));
                var completed = chapterPuzzles[index];
                Assert.That(chapterProgression.ApplyCompletionEvent(
                    new PuzzleCompletionEvent(completed.completionEventId, completed.id)), Is.True);

                if (index == 1)
                {
                    chapterProgression = new ProgressionService(
                        new StoryCatalog { storyBeats = chapterStories },
                        new PuzzleCatalog { puzzles = chapterPuzzles },
                        store);
                    Assert.That(chapterProgression.GetNextAvailablePuzzle().id, Is.EqualTo("puzzle.three"));
                    Assert.That(chapterProgression.GetRewardBalance("currency.test"), Is.EqualTo(5));
                    Assert.That(chapterProgression.ApplyCompletionEvent(
                        new PuzzleCompletionEvent("event.one", "puzzle.one")), Is.False);
                }
            }

            Assert.That(chapterProgression.GetNextAvailablePuzzle(), Is.Null);
            Assert.That(chapterProgression.IsStoryBeatUnlocked("story.ending"), Is.True);
            Assert.That(chapterProgression.GetRewardBalance("currency.test"), Is.EqualTo(14));
            Assert.That(chapterProgression.ApplyCompletionEvent(
                new PuzzleCompletionEvent("event.four", "puzzle.four")), Is.False);
            Assert.That(chapterProgression.GetRewardBalance("currency.test"), Is.EqualTo(14));

            chapterProgression.ResetProgress();
            Assert.That(chapterProgression.GetNextAvailablePuzzle().id, Is.EqualTo("puzzle.one"));
            Assert.That(chapterProgression.IsStoryBeatUnlocked("story.ending"), Is.False);
            Assert.That(chapterProgression.GetRewardBalance("currency.test"), Is.EqualTo(0));
        }

        private static PuzzleDefinition MakePuzzle(string id, string beatId, string eventId, string itemId, int rewardAmount)
        {
            return new PuzzleDefinition
            {
                id = id,
                prerequisiteStoryBeatId = beatId,
                completionEventId = eventId,
                goalItemId = itemId + ".goal",
                initialBoardItemIds = new[] { itemId, itemId, "" },
                mergeRules = new[] { new MergeRule { inputA = itemId, inputB = itemId, result = itemId + ".goal" } },
                reward = new RewardDefinition { currencyId = "currency.test", amount = rewardAmount }
            };
        }

        private sealed class MemoryProgressStore : IProgressStore
        {
            private ProgressionState state;
            public int SaveCount { get; private set; }

            public ProgressionState Load() { return state; }
            public void Save(ProgressionState value) { state = value; SaveCount++; }
            public void Clear() { state = null; }
        }
    }
}
