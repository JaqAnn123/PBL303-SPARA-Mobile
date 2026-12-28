<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('audit_logs')) {
            return;
        }

        Schema::create('audit_logs', function (Blueprint $table) {
            $table->id();
            $table->string('actor', 100)->nullable();
            $table->string('actor_type', 50)->nullable();
            $table->string('event_type', 60)->nullable();
            $table->string('action', 30);
            $table->string('object_type', 50)->nullable();
            $table->string('object_id', 50)->nullable();
            $table->text('old_value')->nullable();
            $table->text('new_value')->nullable();
            $table->string('result', 20)->default('SUCCESS');
            $table->dateTime('event_time')->useCurrent();
            $table->string('route')->nullable();
            $table->string('method', 10)->nullable();
            $table->integer('status_code')->nullable();
            $table->string('request_id', 100)->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->text('details')->nullable();

            $table->index('event_time', 'idx_audit_time');
            $table->index(['object_type', 'object_id'], 'idx_audit_obj');
        });
    }

    public function down(): void
    {
        // Audit history may predate this migration and must not be deleted on rollback.
    }
};
