<?php

namespace App\Http\Controllers;

use Carbon\Carbon;
use Illuminate\Support\Facades\{Log, Mail};
use App\Models\{Persetujuan, Peminjaman, Notification, User};
use App\Mail\{ApprovalRequestMail, PeminjamanSelesaiMail, PersetujuanDitolakMail};

class ApprovalTokenController extends Controller
{
    // ── GET /api/approve/{token} ───────────────────────────────────────────
    public function approve(string $token)
    {
        $approval = Persetujuan::where('approval_token', $token)->first();

        if (!$approval) {
            return $this->htmlResponse('❌ Invalid Link', 'Approval token not found.', 'error');
        }

        if ($approval->token_expires_at && $approval->token_expires_at->isPast()) {
            return $this->htmlResponse('⏰ Link Expired', 'This approval link has expired. Please log in to the portal to approve.', 'warning');
        }

        if ($approval->approval_status !== 'pending') {
            $label = $approval->approval_status === 'approved' ? 'already approved' : 'already rejected';
            return $this->htmlResponse('ℹ️ Already Processed', "This loan was {$label} previously.", 'info');
        }

        $loan = Peminjaman::with(['persetujuans', 'ruangan', 'alat', 'peminjam'])->find($approval->loan_id);

        if (!$loan) {
            return $this->htmlResponse('❌ Not Found', 'Loan data not found.', 'error');
        }

        if (in_array($loan->approval_status, ['rejected', 'cancelled'])) {
            return $this->htmlResponse('ℹ️ Cannot Process', 'This loan has already been rejected or cancelled.', 'info');
        }

        // Check order: all previous steps must be approved
        $allApprovals = $loan->persetujuans->sortBy('id');
        $currentIndex = $allApprovals->search(fn ($p) => (int) $p->id === (int) $approval->id);

        for ($i = 0; $i < $currentIndex; $i++) {
            if ($allApprovals[$i]->approval_status !== 'approved') {
                return $this->htmlResponse('⚠️ Not Your Turn', 'The previous approval step is not yet complete.', 'warning');
            }
        }

        // Approve
        $approval->approval_status = 'approved';
        $approval->approval_token  = null; // invalidate token after use
        $approval->updated_at      = Carbon::now();
        $approval->save();

        $itemName     = $loan->ruangan?->room_name ?? $loan->alat?->equipment_name ?? 'Item';
        $approverName = optional($approval->user)->name ?? 'Approver';
        $frontendUrl  = rtrim(env('FRONTEND_URL', env('APP_URL')), '/');
        $dateFmt      = Carbon::parse($loan->activity_date)->translatedFormat('l, d F Y');

        $allApproved = Persetujuan::where('loan_id', $loan->loan_id)
            ->where('approval_status', '!=', 'approved')
            ->doesntExist();

        if ($allApproved) {
            $loan->approval_status = 'approved';
            $loan->save();

            Notification::create([
                'id_number' => $loan->borrower_id,
                'type'      => 'approved',
                'title'     => 'Loan Approved ✅',
                'message'   => "Loan of {$itemName} has been approved by all parties and is ready to use.",
                'loan_id'   => $loan->loan_id,
            ]);

            $borrower = User::where('id_number', $loan->borrower_id)->first();
            if ($borrower?->email) {
                try {
                    Mail::to($borrower->email)->send(new PeminjamanSelesaiMail(
                        namaPeminjam: $borrower->name,
                        itemName:     $itemName,
                        link:         $frontendUrl . '/riwayat',
                    ));
                } catch (\Throwable $e) {
                    Log::warning('Failed to send completed email', ['error' => $e->getMessage()]);
                }
            }

            return $this->htmlResponse('✅ Approved', "Loan of <strong>{$itemName}</strong> has been approved. The borrower will be notified.", 'success');
        }

        // Progress notification to borrower
        Notification::create([
            'id_number' => $loan->borrower_id,
            'type'      => 'progress',
            'title'     => 'Approval in Progress',
            'message'   => "{$itemName} approved by {$approverName}. Waiting for next step.",
            'loan_id'   => $loan->loan_id,
        ]);

        // Send to next approver
        $next = Persetujuan::where('loan_id', $loan->loan_id)
            ->where('id', '>', $approval->id)
            ->orderBy('id')->first();

        if ($next) {
            $nextToken = self::generateToken($next);

            if ($next->approver_id_number) {
                $nextUser = User::where('id_number', $next->approver_id_number)->first();

                Notification::create([
                    'id_number' => $next->approver_id_number,
                    'type'      => 'pending',
                    'title'     => 'Approval Required',
                    'message'   => "{$itemName} approved by {$approverName}, needs your approval.",
                    'loan_id'   => $loan->loan_id,
                ]);

                if ($nextUser?->email) {
                    $role = match ($nextUser->role) { 'pic' => 'PIC', 'admin' => 'Admin', default => ucfirst($nextUser->role) };
                    try {
                        Mail::to($nextUser->email)->send(new ApprovalRequestMail(
                            namaApprover: $nextUser->name,
                            namaPeminjam: $loan->peminjam?->name ?? 'Borrower',
                            itemName:     $itemName,
                            namaKegiatan: $loan->activity_name,
                            tanggal:      $dateFmt,
                            jamMulai:     $loan->start_time,
                            jamSelesai:   $loan->end_time,
                            peran:        $role,
                            linkSetujui:  url("/api/approve/{$nextToken}"),
                            linkTolak:    url("/api/tolak/{$nextToken}"),
                        ));
                    } catch (\Throwable $e) {
                        Log::warning('Failed to send approval email', ['error' => $e->getMessage()]);
                    }
                }
            } else {
                foreach (User::where('role', 'admin')->get() as $admin) {
                    Notification::create([
                        'id_number' => $admin->id_number,
                        'type'      => 'pending',
                        'title'     => 'Admin Approval Required',
                        'message'   => "{$itemName} approved by {$approverName}, waiting for Admin approval.",
                        'loan_id'   => $loan->loan_id,
                    ]);

                    if ($admin->email) {
                        try {
                            Mail::to($admin->email)->send(new ApprovalRequestMail(
                                namaApprover: $admin->name,
                                namaPeminjam: $loan->peminjam?->name ?? 'Borrower',
                                itemName:     $itemName,
                                namaKegiatan: $loan->activity_name,
                                tanggal:      $dateFmt,
                                jamMulai:     $loan->start_time,
                                jamSelesai:   $loan->end_time,
                                peran:        'Admin',
                                linkSetujui:  url("/api/approve/{$nextToken}"),
                                linkTolak:    url("/api/tolak/{$nextToken}"),
                            ));
                        } catch (\Throwable $e) {
                            Log::warning('Failed to send admin approval email', ['error' => $e->getMessage()]);
                        }
                    }
                }
            }
        }

        return $this->htmlResponse('✅ Approved', "Loan of <strong>{$itemName}</strong> approved. Request forwarded to the next step.", 'success');
    }

    // ── GET /api/tolak/{token} ─────────────────────────────────────────────
    public function tolak(string $token)
    {
        $approval = Persetujuan::where('approval_token', $token)->first();

        if (!$approval) {
            return $this->htmlResponse('❌ Invalid Link', 'Approval token not found.', 'error');
        }

        if ($approval->token_expires_at && $approval->token_expires_at->isPast()) {
            return $this->htmlResponse('⏰ Link Expired', 'This rejection link has expired.', 'warning');
        }

        if ($approval->approval_status !== 'pending') {
            $label = $approval->approval_status === 'approved' ? 'already approved' : 'already rejected';
            return $this->htmlResponse('ℹ️ Already Processed', "This loan was {$label} previously.", 'info');
        }

        $loan = Peminjaman::with(['ruangan', 'alat', 'peminjam'])->find($approval->loan_id);

        $approval->approval_status = 'rejected';
        $approval->approval_token  = null;
        $approval->updated_at      = Carbon::now();
        $approval->save();

        if ($loan && $loan->approval_status !== 'rejected') {
            $loan->approval_status = 'rejected';
            $loan->save();
        }

        $itemName    = $loan?->ruangan?->room_name ?? $loan?->alat?->equipment_name ?? 'Item';
        $rejectorName = optional($approval->user)->name ?? 'Approver';
        $frontendUrl  = rtrim(env('FRONTEND_URL', env('APP_URL')), '/');

        if ($loan) {
            Notification::create([
                'id_number' => $loan->borrower_id,
                'type'      => 'rejected',
                'title'     => 'Loan Rejected',
                'message'   => "Loan of {$itemName} was rejected by {$rejectorName}.",
                'loan_id'   => $loan->loan_id,
            ]);

            $borrower = User::where('id_number', $loan->borrower_id)->first();
            $role     = optional($approval->user)->role ?? 'admin';
            $tahap    = match ($role) { 'pic' => 'PIC', 'admin' => 'Admin', 'lecturer' => 'Responsible Party', default => ucfirst($role) };

            if ($borrower?->email) {
                try {
                    Mail::to($borrower->email)->send(new PersetujuanDitolakMail(
                        namaPeminjam: $borrower->name,
                        itemName:     $itemName,
                        penolaName:   $rejectorName,
                        tahap:        $tahap,
                        link:         $frontendUrl . '/riwayat',
                    ));
                } catch (\Throwable $e) {
                    Log::warning('Failed to send rejection email', ['error' => $e->getMessage()]);
                }
            }
        }

        return $this->htmlResponse('❌ Rejected', "Loan of <strong>{$itemName}</strong> has been rejected. The borrower will be notified.", 'error');
    }

    // ── Static helper: generate & save token ──────────────────────────────
    public static function generateToken(Persetujuan $approval): string
    {
        $token = bin2hex(random_bytes(32));
        $approval->update([
            'approval_token'   => $token,
            'token_expires_at' => Carbon::now()->addDays(7),
        ]);
        return $token;
    }

    // ── HTML response helper ───────────────────────────────────────────────
    private function htmlResponse(string $title, string $message, string $type): \Illuminate\Http\Response
    {
        $colors = [
            'success' => ['bg' => '#f0fdf4', 'border' => '#16a34a', 'icon_bg' => '#dcfce7', 'text' => '#15803d'],
            'error'   => ['bg' => '#fef2f2', 'border' => '#dc2626', 'icon_bg' => '#fee2e2', 'text' => '#b91c1c'],
            'warning' => ['bg' => '#fffbeb', 'border' => '#d97706', 'icon_bg' => '#fef3c7', 'text' => '#b45309'],
            'info'    => ['bg' => '#eff6ff', 'border' => '#2563eb', 'icon_bg' => '#dbeafe', 'text' => '#1d4ed8'],
        ];
        $c           = $colors[$type] ?? $colors['info'];
        $appName     = config('app.name', 'SPARA');
        $frontendUrl = rtrim(env('FRONTEND_URL', env('APP_URL')), '/');

        $html = <<<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>{$title} — {$appName}</title>
  <style>
    *{box-sizing:border-box;margin:0;padding:0}
    body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;background:#f3f4f6;min-height:100vh;display:flex;align-items:center;justify-content:center;padding:24px}
    .card{background:{$c['bg']};border:2px solid {$c['border']};border-radius:16px;padding:40px 48px;max-width:480px;width:100%;text-align:center;box-shadow:0 4px 24px rgba(0,0,0,.08)}
    h1{color:{$c['text']};font-size:22px;font-weight:700;margin-bottom:12px}
    p{color:#374151;font-size:15px;line-height:1.6;margin-bottom:24px}
    .btn{display:inline-block;background:{$c['border']};color:#fff;text-decoration:none;font-weight:600;font-size:14px;padding:11px 28px;border-radius:8px}
    .footer{margin-top:28px;color:#9ca3af;font-size:12px}
  </style>
</head>
<body>
  <div class="card">
    <h1>{$title}</h1>
    <p>{$message}</p>
    <a class="btn" href="{$frontendUrl}">Back to Portal</a>
    <div class="footer">&copy; {$appName}</div>
  </div>
</body>
</html>
HTML;
        return response($html, 200)->header('Content-Type', 'text/html');
    }
}
