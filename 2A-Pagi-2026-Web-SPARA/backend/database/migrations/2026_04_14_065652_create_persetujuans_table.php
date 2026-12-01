<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('approvals', function (Blueprint $table) {
            $table->id();

            $table->unsignedBigInteger('loan_id');
            $table->unsignedBigInteger('approver_id_number')->nullable();
            $table->enum('approval_status', ['pending', 'approved', 'rejected', 'cancelled'])->default('pending');
            $table->string('rejection_reason')->nullable();
            $table->string('approval_token', 64)->nullable()->unique();
            $table->timestamp('token_expires_at')->nullable();

            $table->foreign('loan_id')->references('loan_id')->on('loans')->onDelete('cascade');
            $table->foreign('approver_id_number')->references('id_number')->on('users')->onDelete('cascade');

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('approvals');
    }
};
