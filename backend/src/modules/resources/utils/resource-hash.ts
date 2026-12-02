import * as crypto from 'crypto';

const MAX_FILE_BYTES = 100 * 1024 * 1024; // 100 MB
const FETCH_TIMEOUT_MS = 20_000;

/**
 * Computes a SHA-256 fingerprint of the actual study-material bytes
 * (fetched from the storage URL at approval time), bound to the resource
 * record via its id and courseId so identical files yield distinct hashes.
 *
 * Returns null when the material cannot be fetched — callers must then
 * skip the on-chain anchor rather than record a metadata-only hash,
 * so a replaced file can never silently keep a valid anchor.
 */
export async function computeResourceHash(
  fileUrl: string,
  resourceId: string,
  courseId: string,
): Promise<string | null> {
  try {
    const response = await fetch(fileUrl, {
      signal: AbortSignal.timeout(FETCH_TIMEOUT_MS),
    });
    if (!response.ok) {
      return null;
    }
    const declared = Number(response.headers.get('content-length'));
    if (Number.isFinite(declared) && declared > MAX_FILE_BYTES) {
      return null;
    }
    const buffer = Buffer.from(await response.arrayBuffer());
    if (buffer.length === 0 || buffer.length > MAX_FILE_BYTES) {
      return null;
    }
    const hash = crypto.createHash('sha256');
    hash.update(buffer);
    hash.update(resourceId);
    hash.update(courseId);
    return hash.digest('hex');
  } catch {
    return null;
  }
}
