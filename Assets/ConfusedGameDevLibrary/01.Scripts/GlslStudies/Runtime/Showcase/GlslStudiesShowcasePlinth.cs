using System.Collections.Generic;
using UnityEngine;

namespace ConfusedGameDev.GlslStudies
{
    /// <summary>
    /// One study in a showcase gallery. Cheap studies are drawn by <see cref="studyRenderer"/> directly. Costly ones
    /// (Heavy cost rating, Tier C scenes) are saved with a plain dormant material and only drawn live while
    /// <see cref="GlslStudiesShowcaseFocus"/> picks them, so a gallery never draws many of them at once.
    /// </summary>
    [ExecuteAlways]
    public class GlslStudiesShowcasePlinth : MonoBehaviour
    {
        public enum Gate
        {
            /// <summary>Always live.</summary>
            None,
            /// <summary>Heavy cost rating: live when near the camera.</summary>
            Heavy,
            /// <summary>Tier C raymarched scene: live when it is the nearest scene in front of the camera.</summary>
            Scene,
            /// <summary>Known to stall the GPU: live only when <see cref="forceLive"/> is set.</summary>
            Manual,
        }

        [Tooltip("Upstream study, collection/stem.")]
        public string study;
        [Tooltip("Tier and cost, as shown on the label.")]
        public string summary;
        public Gate gate;
        [Tooltip("The renderer that shows the study (material slot 0).")]
        public MeshRenderer studyRenderer;
        [Tooltip("The study's material. For a gated plinth, the saved renderer holds the dormant material instead.")]
        public Material liveMaterial;
        [Tooltip("Draw live regardless of the focus (needed for Manual studies). Costly: use one at a time.")]
        public bool forceLive;

        static readonly List<GlslStudiesShowcasePlinth> s_All = new List<GlslStudiesShowcasePlinth>();
        public static IReadOnlyList<GlslStudiesShowcasePlinth> all => s_All;

        GameObject m_Live;   // hidden, never saved: the live copy of a gated study
        bool m_Focused;

        public bool isLive => gate == Gate.None || m_Live != null;

        void OnEnable()
        {
            s_All.Add(this);
            Apply();
        }

        void OnDisable()
        {
            s_All.Remove(this);
            Despawn();
        }

        void OnValidate()
        {
            if (isActiveAndEnabled)
                Apply();
        }

        /// <summary>Called by the focus each update.</summary>
        public void SetFocused(bool focused)
        {
            if (focused == m_Focused)
                return;
            m_Focused = focused;
            Apply();
        }

        void Apply()
        {
            bool want = gate == Gate.None ? false : forceLive || (m_Focused && gate != Gate.Manual);
            if (want == (m_Live != null))
                return;
            if (want)
                Spawn();
            else
                Despawn();
        }

        void Spawn()
        {
            if (studyRenderer == null || liveMaterial == null)
                return;
            var filter = studyRenderer.GetComponent<MeshFilter>();
            m_Live = new GameObject(studyRenderer.name + " (live)") { hideFlags = HideFlags.HideAndDontSave };
            var t = m_Live.transform;
            t.SetParent(studyRenderer.transform, false);
            m_Live.AddComponent<MeshFilter>().sharedMesh = filter != null ? filter.sharedMesh : null;
            var mats = studyRenderer.sharedMaterials;
            mats[0] = liveMaterial;
            var r = m_Live.AddComponent<MeshRenderer>();
            r.sharedMaterials = mats;
            // Not serialized, so hiding the dormant copy does not mark the scene modified.
            studyRenderer.forceRenderingOff = true;
        }

        void Despawn()
        {
            if (studyRenderer != null)
                studyRenderer.forceRenderingOff = false;
            if (m_Live == null)
                return;
            if (Application.isPlaying)
                Destroy(m_Live);
            else
                DestroyImmediate(m_Live);
            m_Live = null;
        }
    }
}
