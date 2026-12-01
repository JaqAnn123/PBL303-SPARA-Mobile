<?php

use Illuminate\Database\Migrations\Migration;

// This migration is a no-op because approval_status enums (including 'cancelled')
// are already defined in the loans and approvals table creation migrations.
return new class extends Migration
{
    public function up(): void {}
    public function down(): void {}
};
