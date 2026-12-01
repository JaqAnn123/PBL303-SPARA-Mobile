<?php

use Illuminate\Database\Migrations\Migration;

// This migration is a no-op because approval_token and token_expires_at are
// already included in 2026_04_14_065652_create_persetujuans_table.php (approvals table)
return new class extends Migration
{
    public function up(): void {}
    public function down(): void {}
};
