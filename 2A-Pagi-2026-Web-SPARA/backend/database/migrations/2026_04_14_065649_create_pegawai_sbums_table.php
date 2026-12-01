<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('sbum_employees', function (Blueprint $table) {
            $table->unsignedBigInteger('id_number')->primary();
            $table->foreign('id_number')->references('id_number')->on('users')->onDelete('cascade');
            $table->enum('role', ['admin', 'chair'])->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sbum_employees');
    }
};
