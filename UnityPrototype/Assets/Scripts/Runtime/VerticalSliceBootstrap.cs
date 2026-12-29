using System;
using UnityEngine;

namespace WalkingCastle.VerticalSlice
{
    public sealed class VerticalSliceBootstrap : MonoBehaviour
    {
        private const string ProgressKey = "walking-castle.vertical-slice.progress.v1";
        private const string FlightKey = "walking-castle.vertical-slice.auto-flight";

        private ProgressionService progression;
        private MergePuzzleSession puzzleSession;
        private StoryCatalog stories;
        private PuzzleCatalog puzzles;
        private LocalizationCatalog localization;
        private string statusKey;
        private string fatalError;
        private string activePuzzleId;
        private bool autoFlight;
        private float flightProgress;
        private Vector2 scrollPosition;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        private static void CreateRuntimeUi()
        {
            if (FindObjectOfType<VerticalSliceBootstrap>() != null)
                return;
            var root = new GameObject("Walking Castle Vertical Slice");
            DontDestroyOnLoad(root);
            root.AddComponent<VerticalSliceBootstrap>();
        }

        private void Start()
        {
            autoFlight = PlayerPrefs.GetInt(FlightKey, 1) != 0;
            try
            {
                stories = LoadCatalog<StoryCatalog>("Content/stories");
                puzzles = LoadCatalog<PuzzleCatalog>("Content/puzzles");
                localization = LoadCatalog<LocalizationCatalog>("Content/localization-tr");
                ContentValidator.Validate(stories, puzzles, localization);
                progression = new ProgressionService(stories, puzzles, new PlayerPrefsProgressStore(ProgressKey));
                ActivateNextPuzzle();
                statusKey = activePuzzleId == null ? "ui.chapter_complete" : "ui.ready";
            }
            catch (Exception exception)
            {
                fatalError = exception.Message;
                Debug.LogException(exception, this);
            }
        }

        private void OnGUI()
        {
            var panelWidth = Mathf.Max(0f, Mathf.Min(Screen.width - 24f, 720f));
            var panelHeight = Mathf.Max(0f, Screen.height - 24f);
            var panel = new Rect((Screen.width - panelWidth) * 0.5f, 12f, panelWidth, panelHeight);
            GUILayout.BeginArea(panel, GUI.skin.box);
            scrollPosition = GUILayout.BeginScrollView(scrollPosition);
            GUILayout.Space(10f);
            GUILayout.Label(L("ui.title"), HeaderStyle());
            GUILayout.Label(L("ui.subtitle"), BodyStyle());
            GUILayout.Space(8f);

            if (!string.IsNullOrEmpty(fatalError))
            {
                GUILayout.Label(L("ui.content_error") + " " + fatalError, BodyStyle());
            }
            else if (progression != null)
            {
                DrawStory();
                DrawPuzzle();
                DrawOptionalFlight();
                DrawFooter();
            }

            GUILayout.EndScrollView();
            GUILayout.EndArea();
        }

        private void Update()
        {
            if (autoFlight)
                flightProgress = Mathf.Repeat(flightProgress + Time.deltaTime * 0.04f, 1f);
        }

        private void DrawStory()
        {
            GUILayout.Label(L("ui.story_heading"), SectionStyle());
            var unlocked = progression.GetUnlockedStoryBeats();
            if (unlocked.Count == 0)
                GUILayout.Label(L("ui.no_story"), BodyStyle());

            foreach (var beat in unlocked)
            {
                GUILayout.BeginVertical(GUI.skin.box);
                GUILayout.Label(L(beat.dialogueKey), BodyStyle());
                GUILayout.Label(L("ui.objective") + " " + L(beat.objectiveKey), SmallStyle());
                GUILayout.EndVertical();
            }
        }

        private void DrawPuzzle()
        {
            GUILayout.Space(8f);
            GUILayout.Label(L("ui.puzzle_heading"), SectionStyle());
            var puzzle = FindPuzzle(activePuzzleId);
            if (puzzle == null)
            {
                GUILayout.Label(L("ui.chapter_complete"), BodyStyle());
                if (!string.IsNullOrEmpty(statusKey))
                    GUILayout.Label(L(statusKey), SmallStyle());
                return;
            }
            if (!progression.IsStoryBeatUnlocked(puzzle.prerequisiteStoryBeatId))
            {
                GUILayout.Label(L("ui.puzzle_locked"), BodyStyle());
                return;
            }

            GUILayout.Label(L(puzzle.titleKey), BodyStyle());
            GUILayout.Label(L(puzzle.instructionsKey), SmallStyle());
            GUILayout.BeginHorizontal();
            for (var index = 0; index < puzzleSession.CellCount; index++)
            {
                var cell = puzzleSession.GetCell(index);
                var buttonText = string.IsNullOrEmpty(cell) ? "—" : L(cell);
                var selected = puzzleSession.IsSelected(index);
                var label = selected ? "◆ " + buttonText : buttonText;
                if (GUILayout.Button(label, GUILayout.MinHeight(72f), GUILayout.ExpandWidth(true)))
                    puzzleSession.SelectCell(index);
            }
            GUILayout.EndHorizontal();

            GUI.enabled = puzzleSession.CanMerge;
            if (GUILayout.Button(L("ui.merge"), GUILayout.MinHeight(48f)))
                MergeSelected();
            GUI.enabled = true;

            if (!string.IsNullOrEmpty(statusKey))
                GUILayout.Label(L(statusKey), SmallStyle());
            GUILayout.Label(L("ui.reward") + " " + puzzle.reward.amount + " " + L(puzzle.reward.currencyId) +
                "  •  " + L("ui.current_balance") + " " + progression.GetRewardBalance(puzzle.reward.currencyId), SmallStyle());
        }

        private void DrawOptionalFlight()
        {
            GUILayout.Space(8f);
            GUILayout.Label(L("ui.flight_heading"), SectionStyle());
            GUILayout.Label(L("ui.flight_description"), SmallStyle());
            var nextValue = GUILayout.Toggle(autoFlight, L("ui.auto_flight"), GUI.skin.button, GUILayout.MinHeight(44f));
            if (nextValue != autoFlight)
            {
                autoFlight = nextValue;
                PlayerPrefs.SetInt(FlightKey, autoFlight ? 1 : 0);
                PlayerPrefs.Save();
            }
            GUILayout.Label(L("ui.flight_route"), SmallStyle());
            GUI.enabled = !autoFlight;
            flightProgress = GUILayout.HorizontalSlider(flightProgress, 0f, 1f, GUILayout.Height(28f));
            if (!autoFlight && GUILayout.Button(L("ui.manual_flight_step"), GUILayout.MinHeight(40f)))
                flightProgress = Mathf.Repeat(flightProgress + 0.2f, 1f);
            GUI.enabled = true;
            GUILayout.Label(autoFlight ? L("ui.flight_auto_active") : L("ui.flight_manual_active"), SmallStyle());
        }

        private void DrawFooter()
        {
            GUILayout.Space(10f);
            if (GUILayout.Button(L("ui.reset"), GUILayout.MinHeight(42f)))
            {
                progression.ResetProgress();
                ActivateNextPuzzle();
                statusKey = "ui.ready";
            }
        }

        private void MergeSelected()
        {
            PuzzleCompletionEvent completion;
            if (!puzzleSession.TryMergeSelected(out completion))
            {
                statusKey = "ui.invalid_merge";
                return;
            }

            if (completion == null)
                return;

            if (!progression.ApplyCompletionEvent(completion))
            {
                Debug.LogError("Puzzle emitted a completion event that progression did not accept: " + completion.eventId, this);
                statusKey = "ui.progression_error";
                return;
            }

            ActivateNextPuzzle();
            statusKey = activePuzzleId == null ? "ui.chapter_complete" : "ui.puzzle_solved_next";
        }

        private void ActivateNextPuzzle()
        {
            var nextPuzzle = progression.GetNextAvailablePuzzle();
            activePuzzleId = nextPuzzle == null ? null : nextPuzzle.id;
            puzzleSession = nextPuzzle == null ? null : new MergePuzzleSession(nextPuzzle);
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

        private string L(string key)
        {
            if (localization == null || localization.entries == null)
                return key;
            foreach (var entry in localization.entries)
            {
                if (entry.key == key && !string.IsNullOrEmpty(entry.tr))
                    return entry.tr;
            }
            return key;
        }

        private static T LoadCatalog<T>(string resourcePath)
        {
            var asset = Resources.Load<TextAsset>(resourcePath);
            if (asset == null)
                throw new InvalidOperationException("Missing Resources/" + resourcePath + ".json");
            var catalog = JsonUtility.FromJson<T>(asset.text);
            if (catalog == null)
                throw new InvalidOperationException("Could not parse Resources/" + resourcePath + ".json");
            return catalog;
        }

        private static GUIStyle HeaderStyle()
        {
            return new GUIStyle(GUI.skin.label) { fontSize = 25, fontStyle = FontStyle.Bold, alignment = TextAnchor.MiddleCenter };
        }

        private static GUIStyle SectionStyle()
        {
            return new GUIStyle(GUI.skin.label) { fontSize = 18, fontStyle = FontStyle.Bold };
        }

        private static GUIStyle BodyStyle()
        {
            return new GUIStyle(GUI.skin.label) { fontSize = 16, wordWrap = true };
        }

        private static GUIStyle SmallStyle()
        {
            return new GUIStyle(GUI.skin.label) { fontSize = 13, wordWrap = true };
        }

        private sealed class PlayerPrefsProgressStore : IProgressStore
        {
            private readonly string key;

            public PlayerPrefsProgressStore(string storageKey)
            {
                key = storageKey;
            }

            public ProgressionState Load()
            {
                if (!PlayerPrefs.HasKey(key))
                    return new ProgressionState();
                var json = PlayerPrefs.GetString(key);
                var loaded = JsonUtility.FromJson<ProgressionState>(json);
                if (loaded == null)
                    throw new InvalidOperationException("Saved progression data is invalid; reset progress to start fresh.");
                return loaded;
            }

            public void Save(ProgressionState state)
            {
                PlayerPrefs.SetString(key, JsonUtility.ToJson(state));
                PlayerPrefs.Save();
            }

            public void Clear()
            {
                PlayerPrefs.DeleteKey(key);
                PlayerPrefs.Save();
            }
        }
    }
}
