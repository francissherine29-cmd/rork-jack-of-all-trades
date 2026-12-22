import * as ImageManipulator from 'expo-image-manipulator';

/**
 * Sends a provider application — details plus the three document photos —
 * to the app's inbox, which stores it and emails the owner. Debug builds
 * talk to the preview inbox; release builds use the published one.
 */
const BACKEND_URL = __DEV__
  ? 'https://ccf0yozyn1v7lawctjjg9-web-jack-of-all-trades-api.rork.live'
  : 'https://jack-of-all-trades-api.rork.app';

export interface ProviderApplicationPayload {
  businessName: string;
  category: string;
  area: string;
  phone: string;
  email: string;
  description: string;
  idType: string;
  documents: {
    photo: { mime: string; dataBase64: string };
    id: { mime: string; dataBase64: string };
    license: { mime: string; dataBase64: string };
  };
}

/** Downscales a picked image to a JPEG (max 1400px) encoded as base64. */
async function uriToDocument(uri: string): Promise<{ mime: string; dataBase64: string } | null> {
  const first = await ImageManipulator.manipulateAsync(
    uri,
    [],
    { format: ImageManipulator.SaveFormat.JPEG, compress: 0.82, base64: true },
  );
  let result = first;
  const longest = Math.max(first.width, first.height);
  if (longest > 1400) {
    const scale = 1400 / longest;
    result = await ImageManipulator.manipulateAsync(
      uri,
      [{ resize: { width: Math.round(first.width * scale), height: Math.round(first.height * scale) } }],
      { format: ImageManipulator.SaveFormat.JPEG, compress: 0.82, base64: true },
    );
  }
  if (!result.base64) return null;
  return { mime: 'image/jpeg', dataBase64: result.base64 };
}

/** Returns true when the inbox accepted the application. */
export async function sendProviderApplication(
  details: Omit<ProviderApplicationPayload, 'documents'>,
  photoUri: string,
  idUri: string,
  licenseUri: string,
): Promise<boolean> {
  const [photo, id, license] = await Promise.all([
    uriToDocument(photoUri),
    uriToDocument(idUri),
    uriToDocument(licenseUri),
  ]);
  if (!photo || !id || !license) return false;

  const response = await fetch(`${BACKEND_URL}/provider-applications`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ ...details, documents: { photo, id, license } }),
  });
  return response.ok;
}
