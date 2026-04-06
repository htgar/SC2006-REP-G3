const DEFAULT_API_URL = '/api';

function sanitizePath(pathname: string): string {
  const trimmed = pathname.replace(/\/+$/, '');
  return trimmed || '/';
}

export function resolveApiUrl(): string {
  const rawApiUrl = import.meta.env.VITE_API_URL?.trim();
  if (!rawApiUrl) return DEFAULT_API_URL;
  if (rawApiUrl.startsWith('/')) return sanitizePath(rawApiUrl);

  try {
    const parsed = new URL(rawApiUrl, window.location.origin);
    if (parsed.hostname === '0.0.0.0') {
      return DEFAULT_API_URL;
    }
    return `${parsed.origin}${sanitizePath(parsed.pathname)}`;
  } catch {
    return DEFAULT_API_URL;
  }
}

export function resolveApiOrigin(): string {
  const apiUrl = resolveApiUrl();
  if (apiUrl.startsWith('/')) return '';
  return apiUrl.replace(/\/api\/?$/, '');
}

export function resolveSocketUrl(): string {
  return resolveApiOrigin() || window.location.origin;
}
