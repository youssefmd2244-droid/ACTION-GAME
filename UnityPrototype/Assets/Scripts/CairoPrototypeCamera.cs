using UnityEngine;

public class CairoPrototypeCamera : MonoBehaviour
{
    public Transform target;
    public Vector3 offset = new Vector3(0, 4.2f, -6.5f);
    public float smooth = 10f;
    void LateUpdate()
    {
        if (!target) return;
        Vector3 desired = target.position + target.rotation * offset;
        transform.position = Vector3.Lerp(transform.position, desired, smooth * Time.deltaTime);
        transform.LookAt(target.position + Vector3.up * 1.35f);
    }
}
