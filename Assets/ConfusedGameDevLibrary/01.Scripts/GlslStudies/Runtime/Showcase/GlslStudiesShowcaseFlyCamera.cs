using UnityEngine;
#if GS_INPUT_SYSTEM
using UnityEngine.InputSystem;
#endif

namespace ConfusedGameDev.GlslStudies
{
    /// <summary>Play-mode camera for the showcase galleries: hold the right mouse button to look, WASD to move, Q/E down/up, Shift faster.</summary>
    public class GlslStudiesShowcaseFlyCamera : MonoBehaviour
    {
        public float speed = 2.5f;
        public float fastMultiplier = 3f;
        public float lookSensitivity = 0.15f;

        float m_Yaw, m_Pitch;

        void Start()
        {
            var e = transform.eulerAngles;
            m_Yaw = e.y;
            m_Pitch = e.x > 180f ? e.x - 360f : e.x;
        }

        void Update()
        {
            Vector3 move = Vector3.zero;
            Vector2 look = Vector2.zero;
            bool looking = false, fast = false;
#if GS_INPUT_SYSTEM && ENABLE_INPUT_SYSTEM
            var kb = Keyboard.current;
            var mouse = Mouse.current;
            if (kb != null)
            {
                move.x = (kb.dKey.isPressed ? 1f : 0f) - (kb.aKey.isPressed ? 1f : 0f);
                move.z = (kb.wKey.isPressed ? 1f : 0f) - (kb.sKey.isPressed ? 1f : 0f);
                move.y = (kb.eKey.isPressed ? 1f : 0f) - (kb.qKey.isPressed ? 1f : 0f);
                fast = kb.leftShiftKey.isPressed;
            }
            if (mouse != null && mouse.rightButton.isPressed)
            {
                looking = true;
                look = mouse.delta.ReadValue();
            }
#elif ENABLE_LEGACY_INPUT_MANAGER
            move.x = (Input.GetKey(KeyCode.D) ? 1f : 0f) - (Input.GetKey(KeyCode.A) ? 1f : 0f);
            move.z = (Input.GetKey(KeyCode.W) ? 1f : 0f) - (Input.GetKey(KeyCode.S) ? 1f : 0f);
            move.y = (Input.GetKey(KeyCode.E) ? 1f : 0f) - (Input.GetKey(KeyCode.Q) ? 1f : 0f);
            fast = Input.GetKey(KeyCode.LeftShift);
            if (Input.GetMouseButton(1))
            {
                looking = true;
                look = new Vector2(Input.GetAxis("Mouse X"), Input.GetAxis("Mouse Y")) * 10f;
            }
#endif
            if (looking)
            {
                m_Yaw += look.x * lookSensitivity;
                m_Pitch = Mathf.Clamp(m_Pitch - look.y * lookSensitivity, -89f, 89f);
                transform.rotation = Quaternion.Euler(m_Pitch, m_Yaw, 0f);
            }
            float s = speed * (fast ? fastMultiplier : 1f) * Time.deltaTime;
            transform.position += (transform.right * move.x + transform.forward * move.z + Vector3.up * move.y) * s;
        }
    }
}
