using System.Collections.Generic;
using UnityEngine;

namespace ConfusedGameDev.GlslStudies
{
    /// <summary>
    /// Turns gated showcase studies live by distance to the camera: up to <see cref="maxHeavy"/> Heavy studies and
    /// <see cref="maxScenes"/> Tier C scenes, the nearest ones in front of the camera within <see cref="radius"/>.
    /// Uses the main camera in Play mode and the Scene view camera in Edit mode, so a gallery can be browsed
    /// in either.
    /// </summary>
    [ExecuteAlways]
    public class GlslStudiesShowcaseFocus : MonoBehaviour
    {
        [Tooltip("Studies farther than this from the camera stay dormant.")]
        public float radius = 3.5f;
        [Min(0)] public int maxHeavy = 3;
        [Tooltip("Tier C scenes cost up to seconds per frame at 1080p; keep this at 1.")]
        [Min(0)] public int maxScenes = 1;
        [Tooltip("Also run in Edit mode, following the Scene view camera.")]
        public bool inEditMode = true;

        readonly List<(float d, GlslStudiesShowcasePlinth p)> m_Heavy = new List<(float, GlslStudiesShowcasePlinth)>();
        readonly List<(float d, GlslStudiesShowcasePlinth p)> m_Scenes = new List<(float, GlslStudiesShowcasePlinth)>();
        readonly HashSet<GlslStudiesShowcasePlinth> m_Picked = new HashSet<GlslStudiesShowcasePlinth>();

#if UNITY_EDITOR
        void OnEnable() => UnityEditor.EditorApplication.update += EditorTick;
        void OnDisable()
        {
            UnityEditor.EditorApplication.update -= EditorTick;
            foreach (var p in GlslStudiesShowcasePlinth.all)
                p.SetFocused(false);
        }

        void EditorTick()
        {
            if (!Application.isPlaying && this != null)
                Tick(inEditMode ? UnityEditor.SceneView.lastActiveSceneView?.camera : null);
        }
#endif

        void Update()
        {
            if (Application.isPlaying)
                Tick(Camera.main);
        }

        void Tick(Camera cam)
        {
            m_Heavy.Clear();
            m_Scenes.Clear();
            m_Picked.Clear();
            if (cam != null)
            {
                var origin = cam.transform.position;
                var forward = cam.transform.forward;
                foreach (var p in GlslStudiesShowcasePlinth.all)
                {
                    if (p.gate != GlslStudiesShowcasePlinth.Gate.Heavy && p.gate != GlslStudiesShowcasePlinth.Gate.Scene)
                        continue;
                    var to = p.transform.position - origin;
                    float d = to.magnitude;
                    if (d > radius || Vector3.Dot(to, forward) <= 0f)
                        continue;
                    (p.gate == GlslStudiesShowcasePlinth.Gate.Heavy ? m_Heavy : m_Scenes).Add((d, p));
                }
                Pick(m_Heavy, maxHeavy);
                Pick(m_Scenes, maxScenes);
            }
            foreach (var p in GlslStudiesShowcasePlinth.all)
                p.SetFocused(m_Picked.Contains(p));
        }

        void Pick(List<(float d, GlslStudiesShowcasePlinth p)> list, int max)
        {
            list.Sort((a, b) => a.d.CompareTo(b.d));
            for (int i = 0; i < list.Count && i < max; i++)
                m_Picked.Add(list[i].p);
        }
    }
}
