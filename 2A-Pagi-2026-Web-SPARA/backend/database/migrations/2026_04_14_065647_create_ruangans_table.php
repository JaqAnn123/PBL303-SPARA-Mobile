<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('rooms', function (Blueprint $table) {
            $table->id('room_id');
            $table->string('room_code')->unique();
            $table->string('room_name');
            $table->integer('capacity')->nullable();
            $table->text('room_description')->nullable();
            $table->enum('room_status', ['available', 'maintenance', 'unavailable'])->default('available');
            $table->string('photo_path');

            $table->unsignedBigInteger('building_id');
            $table->foreign('building_id')->references('building_id')->on('buildings')->onDelete('cascade');

            $table->unsignedBigInteger('pic_id_number');
            $table->foreign('pic_id_number')->references('id_number')->on('users');

            $table->unsignedBigInteger('floor_number');
            $table->foreign('floor_number')->references('floor_number')->on('floors')->onDelete('cascade');

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('rooms');
    }
};
