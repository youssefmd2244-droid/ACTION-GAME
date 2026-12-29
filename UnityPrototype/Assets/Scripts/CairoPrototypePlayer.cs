using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class CairoPrototypePlayer : MonoBehaviour
{
    public float moveSpeed = 6f;
    public float gravity = -20f;
    public float turnSpeed = 120f;
    public Transform cameraPivot;
    private CharacterController motor;
    private Vector3 velocity;
    private Vector2 moveTouch;
    private float lookDelta;
    private int moveFinger = -1;
    private int lookFinger = -1;

    void Awake() { motor = GetComponent<CharacterController>(); }

    void Update()
    {
        ReadTouch();
        float h = Input.GetAxisRaw("Horizontal");
        float v = Input.GetAxisRaw("Vertical");
        if (Mathf.Abs(h) < .01f && Mathf.Abs(v) < .01f && moveFinger >= 0)
        { h = moveTouch.x; v = moveTouch.y; }

        float yaw = Input.GetAxis("Mouse X") * turnSpeed * Time.deltaTime;
        if (Mathf.Abs(lookDelta) > 0.01f) yaw += lookDelta * 0.22f;
        transform.Rotate(0, yaw, 0);
        lookDelta = 0;

        Vector3 direction = (transform.right * h + transform.forward * v);
        if (direction.sqrMagnitude > 1) direction.Normalize();
        motor.Move(direction * moveSpeed * Time.deltaTime);

        if (motor.isGrounded && velocity.y < 0) velocity.y = -2f;
        velocity.y += gravity * Time.deltaTime;
        motor.Move(velocity * Time.deltaTime);
        if (Input.GetKeyDown(KeyCode.Space) && motor.isGrounded)
            velocity.y = 7f;
    }

    void ReadTouch()
    {
        moveFinger = -1; lookFinger = -1; moveTouch = Vector2.zero;
        for (int i = 0; i < Input.touchCount; i++)
        {
            Touch t = Input.GetTouch(i);
            if (t.position.x < Screen.width * .48f)
            {
                moveFinger = t.fingerId;
                Vector2 delta = t.position - t.rawPosition;
                moveTouch = new Vector2(Mathf.Clamp(delta.x / 65f, -1, 1), Mathf.Clamp(delta.y / 65f, -1, 1));
            }
            else
            {
                lookFinger = t.fingerId;
                if (t.phase == TouchPhase.Moved) lookDelta += t.deltaPosition.x;
            }
        }
    }

    void OnGUI()
    {
        if (GUI.Button(new Rect(18, Screen.height - 100, 110, 75), "JUMP"))
        {
            if (motor.isGrounded) velocity.y = 7f;
        }
        if (GUI.Button(new Rect(Screen.width - 135, Screen.height - 115, 115, 90), "FIRE"))
            Fire();
        GUI.Label(new Rect(16, 18, 420, 40), "CAIRO SHADOWS // PROTOTYPE");
        GUI.Label(new Rect(16, 48, 520, 30), "Left side: move | Right side: look | FIRE / JUMP");
    }

    void Fire()
    {
        GameObject orb = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        orb.name = "PrototypeProjectile";
        orb.transform.position = transform.position + Vector3.up * 1.35f + transform.forward * 1.1f;
        orb.transform.localScale = Vector3.one * .22f;
        Rigidbody body = orb.AddComponent<Rigidbody>();
        body.useGravity = false;
        body.velocity = transform.forward * 24f;
        Destroy(orb, 2.5f);
    }
}
