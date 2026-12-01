<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('loans', function (Blueprint $table) {
            $table->id('loan_id');
            $table->string('activity_name');
            $table->enum('activity_type', ['academic', 'non-academic']);
            $table->date('activity_date');
            $table->date('start_date')->nullable();
            $table->date('end_date')->nullable();
            $table->time('start_time')->nullable();
            $table->time('end_time')->nullable();
            $table->text('notes')->nullable();
            $table->text('head_reason')->nullable();
            $table->enum('approval_status', ['pending', 'approved', 'rejected', 'cancelled'])->default('pending');

            $table->unsignedBigInteger('borrower_id');
            $table->unsignedBigInteger('equipment_id')->nullable();
            $table->unsignedBigInteger('room_id')->nullable();

            $table->foreign('borrower_id')->references('id_number')->on('users')->onDelete('cascade');
            $table->foreign('equipment_id')->references('equipment_id')->on('equipment')->onDelete('set null');
            $table->foreign('room_id')->references('room_id')->on('rooms')->onDelete('set null');

            $table->timestamp('created_on')->nullable();
            $table->timestamp('modified_on')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('loans');
    }
};
