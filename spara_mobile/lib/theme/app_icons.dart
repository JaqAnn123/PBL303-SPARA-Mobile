import 'package:flutter/material.dart';

import '../models/loan_model.dart';

class AppIcons {
  AppIcons._();

  // FASILITAS
  static const IconData room = Icons.meeting_room_outlined;
  static const IconData equipment = Icons.handyman_outlined;

  // STATUS
  static const IconData statusPending = Icons.schedule_rounded;
  static const IconData statusApproved = Icons.check_circle_outline_rounded;
  static const IconData statusCompleted = Icons.check_circle_outline_rounded;
  static const IconData statusRejected = Icons.cancel_outlined;
  static const IconData statusCancelled = Icons.highlight_off_rounded;

  // ATRIBUT
  static const IconData building = Icons.apartment_outlined;
  static const IconData floor = Icons.stairs_outlined;
  static const IconData capacity = Icons.people_outline;
  static const IconData calendar = Icons.calendar_month_outlined;
  static const IconData location = Icons.location_on_outlined;
  static const IconData letter = Icons.description_outlined;
  static const IconData person = Icons.person_outline;
  static const IconData pic = Icons.assignment_ind_outlined;

  static IconData forFacilityType(String type) {
    return type.trim().toLowerCase() == 'ruangan' ? room : equipment;
  }

  static IconData forLoan({required bool isEquipment}) {
    return isEquipment ? equipment : room;
  }

  static IconData forLoanStatus(LoanStatus status) {
    switch (status) {
      case LoanStatus.pending:
        return statusPending;
      case LoanStatus.approved:
        return statusApproved;
      case LoanStatus.rejected:
        return statusRejected;
      case LoanStatus.cancelled:
        return statusCancelled;
    }
  }

  static IconData forStatusLabel(String status) {
    switch (status.trim().toLowerCase()) {
      case 'disetujui':
      case 'selesai':
      case 'approved':
        return statusApproved;
      case 'ditolak':
      case 'rejected':
        return statusRejected;
      case 'dibatalkan':
      case 'cancelled':
        return statusCancelled;
      default:
        return statusPending;
    }
  }
}
