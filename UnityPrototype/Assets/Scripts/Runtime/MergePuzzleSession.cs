using System;

namespace WalkingCastle.VerticalSlice
{
    public sealed class MergePuzzleSession
    {
        private readonly PuzzleDefinition definition;
        private readonly string[] board;
        private int firstSelection = -1;
        private int secondSelection = -1;
        private bool completionEmitted;

        public MergePuzzleSession(PuzzleDefinition puzzle)
        {
            if (puzzle == null)
                throw new ArgumentNullException("puzzle");
            if (puzzle.initialBoardItemIds == null || puzzle.initialBoardItemIds.Length < 2)
                throw new ArgumentException("A merge puzzle needs at least two cells.", "puzzle");

            definition = puzzle;
            board = (string[])puzzle.initialBoardItemIds.Clone();
        }

        public int CellCount { get { return board.Length; } }

        public string GetCell(int index)
        {
            return board[index];
        }

        public bool IsSelected(int index)
        {
            return firstSelection == index || secondSelection == index;
        }

        public void SelectCell(int index)
        {
            if (index < 0 || index >= board.Length)
                throw new ArgumentOutOfRangeException("index");
            if (string.IsNullOrEmpty(board[index]))
                return;

            if (firstSelection == index)
            {
                firstSelection = secondSelection;
                secondSelection = -1;
                return;
            }

            if (secondSelection == index)
            {
                secondSelection = -1;
                return;
            }

            if (firstSelection < 0)
                firstSelection = index;
            else
                secondSelection = index;
        }

        public bool CanMerge
        {
            get
            {
                if (firstSelection < 0 || secondSelection < 0 || firstSelection == secondSelection)
                    return false;
                return FindRule(board[firstSelection], board[secondSelection]) != null;
            }
        }

        public bool TryMergeSelected(out PuzzleCompletionEvent completion)
        {
            completion = null;
            if (!CanMerge)
                return false;

            var rule = FindRule(board[firstSelection], board[secondSelection]);
            board[firstSelection] = rule.result;
            board[secondSelection] = string.Empty;
            firstSelection = -1;
            secondSelection = -1;

            if (!completionEmitted && ContainsGoal())
            {
                completionEmitted = true;
                completion = new PuzzleCompletionEvent(definition.completionEventId, definition.id);
            }
            return true;
        }

        public void Reset()
        {
            Array.Copy(definition.initialBoardItemIds, board, board.Length);
            firstSelection = -1;
            secondSelection = -1;
            completionEmitted = false;
        }

        private MergeRule FindRule(string itemA, string itemB)
        {
            foreach (var rule in definition.mergeRules)
            {
                if ((rule.inputA == itemA && rule.inputB == itemB) ||
                    (rule.inputA == itemB && rule.inputB == itemA))
                    return rule;
            }
            return null;
        }

        private bool ContainsGoal()
        {
            foreach (var item in board)
            {
                if (item == definition.goalItemId)
                    return true;
            }
            return false;
        }
    }
}
