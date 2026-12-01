<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('equipment', function (Blueprint $table) {
            $table->id('equipment_id');
            $table->string('equipment_code')->unique();
            $table->string('equipment_name');
            $table->text('equipment_description')->nullable();
            $table->enum('equipment_status', ['available', 'maintenance'])->default('available');

            $table->unsignedBigInteger('pic_id_number')->nullable();
            $table->foreign('pic_id_number')->references('id_number')->on('users')->onDelete('set null');

            $table->string('photo_path')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('equipment');
    }
};
