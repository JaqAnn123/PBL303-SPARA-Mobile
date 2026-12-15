<?php

namespace App\Support;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class MediaUrl
{
    public const ROOM_DEFAULT_PLACEHOLDER = 'ruangan/default.jpg';

    public static function cleanRelativePath(?string $raw): ?string
    {
        if ($raw === null) {
            return null;
        }

        $trimmed = trim(str_replace('\\', '/', $raw));
        if ($trimmed === '' || str_contains($trimmed, "\0")) {
            return null;
        }

        if (str_starts_with($trimmed, 'http://') || str_starts_with($trimmed, 'https://')) {
            $pos = strpos($trimmed, '/storage/');
            if ($pos === false) {
                return null;
            }
            $trimmed = substr($trimmed, $pos + strlen('/storage/'));
        }

        $trimmed = ltrim($trimmed, '/');
        if (str_starts_with($trimmed, 'storage/')) {
            $trimmed = substr($trimmed, strlen('storage/'));
        }

        if ($trimmed === '' || str_contains($trimmed, '..')) {
            return null;
        }

        return $trimmed;
    }

    public static function fromPath(?string $raw, ?Request $request = null): ?string
    {
        if ($raw === null || trim($raw) === '') {
            return null;
        }

        $trimmed = trim($raw);
        if ((str_starts_with($trimmed, 'http://') || str_starts_with($trimmed, 'https://')) && !str_contains($trimmed, '/storage/')) {
            return $trimmed;
        }

        $relative = self::cleanRelativePath($trimmed);
        if ($relative === null || $relative === self::ROOM_DEFAULT_PLACEHOLDER) {
            return null;
        }

        if (!Storage::disk('public')->exists($relative)) {
            return null;
        }

        if ($request && $request->getHost() !== '') {
            return rtrim($request->getSchemeAndHttpHost(), '/') . '/storage/' . $relative;
        }

        return asset('storage/' . $relative);
    }

    public static function deletePublic(?string $raw, ?string $allowedPrefix = null): void
    {
        $relative = self::cleanRelativePath($raw);
        if ($relative === null || $relative === self::ROOM_DEFAULT_PLACEHOLDER) {
            return;
        }

        if ($allowedPrefix !== null && !str_starts_with($relative, $allowedPrefix)) {
            return;
        }

        if (Storage::disk('public')->exists($relative)) {
            Storage::disk('public')->delete($relative);
        }
    }
}
