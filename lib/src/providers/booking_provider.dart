import 'package:uuid/uuid.dart';
import 'package:meta/meta.dart';
// Booking Provider - Booking State Management

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:baloch_vehicle_service/src/models/booking_model.dart';
import 'package:baloch_vehicle_service/src/repositories/booking_repository.dart';
import 'package:baloch_vehicle_service/src/utils/result.dart';
import 'package:baloch_vehicle_service/src/constants/app_constants.dart';
import 'package:baloch_vehicle_service/src/utils/logger.dart';

// Booking State
@immutable
sealed class BookingState {
  const BookingState();
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingLoading extends BookingState {
  const BookingLoading();
}

class BookingsLoaded extends BookingState {
  const BookingsLoaded(this.bookings, this.stats);
  final List<Booking> bookings;
  final Map<String, int> stats;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingsLoaded &&
          runtimeType == other.runtimeType &&
          bookings == other.bookings &&
          stats == other.stats;

  @override
  int get hashCode => bookings.hashCode ^ stats.hashCode;
}

class BookingError extends BookingState {
  const BookingError(this.message);
  final String message;
}

class BookingOperationLoading extends BookingState {
  const BookingOperationLoading(this.previousState, this.operation);
  final BookingState previousState;
  final String operation;
}

class BookingDetailLoaded extends BookingState {
  const BookingDetailLoaded(this.booking);
  final Booking booking;
}

// Booking Notifier
class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier(this._bookingRepository) : super(const BookingInitial());
  final BookingRepository _bookingRepository;

  // Load user's bookings
  Future<void> loadBookings(String userId, {String? status}) async {
    state = const BookingLoading();

    var bookingsResult =
        await _bookingRepository.getUserBookings(userId, status: status);
    final bookingsError = bookingsResult.exceptionOrNull;
    if (bookingsError != null) {
      state = BookingError(bookingsError.message);
      return;
    }

    var statsResult = await _bookingRepository.getBookingStats(userId);
    final statsError = statsResult.exceptionOrNull;
    if (statsError != null) {
      state = BookingError(statsError.message);
      return;
    }

    var bookings = bookingsResult.dataOrNull!;
    var stats = statsResult.dataOrNull!;

    state = BookingsLoaded(bookings, stats);
  }

  // Load upcoming bookings
  Future<void> loadUpcomingBookings(String userId) async {
    state = const BookingLoading();
    var result = await _bookingRepository.getUpcomingBookings(userId);
    result.when(
      success: (bookings) => state = BookingsLoaded(bookings, const {}),
      failure: (exception) => state = BookingError(exception.message),
    );
  }

  // Create booking
  Future<Result<Booking>> createBooking(
      BookingFormData formData, String userId) async {
    var previousState = state;
    state = BookingOperationLoading(previousState, 'create');

    try {
      AppLogger.ui('Booking', 'Creating new booking');

      var booking = Booking(
        id: const Uuid().v4(),
        userId: userId,
        vehicleId: formData.vehicleId!,
        serviceCategoryId: formData.serviceCategoryId!,
        serviceDescription: formData.serviceDescription,
        preferredDate: formData.preferredDate!,
        preferredTime: formData.preferredTime!,
        status: AppConstants.statusRequested,
        bookingReference: formData.generateBookingReference(),
        createdAt: DateTime.now(),
      );

      var result = await _bookingRepository.insert(booking);
      result.when(
        success: (newBooking) {
          if (previousState is BookingsLoaded) {
            state = BookingsLoaded(
                [newBooking, ...previousState.bookings], previousState.stats);
          }
        },
        failure: (exception) => state = BookingError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      AppLogger.apiError('CREATE_BOOKING', 'booking', e,
          stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = BookingError(exception.message);
      return Result.failure(exception);
    }
  }

  // Get booking details
  Future<Result<Booking?>> getBookingDetails(String bookingId) async {
    try {
      AppLogger.ui('Booking', 'Loading details for $bookingId');
      var result = await _bookingRepository.getWithRelations(bookingId);
      result.when(
        success: (booking) {
          if (booking != null) {
            state = BookingDetailLoaded(booking);
          }
        },
        failure: (exception) => state = BookingError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BOOKING_DETAILS', 'booking', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Get booking by reference
  Future<Result<Booking?>> getBookingByReference(
      String bookingReference) async {
    try {
      return await _bookingRepository.getByReference(bookingReference);
    } catch (e, stackTrace) {
      AppLogger.apiError('GET_BOOKING_BY_REF', 'booking', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Cancel booking
  Future<Result<Booking>> cancelBooking(String bookingId, String reason) async {
    var previousState = state;
    state = BookingOperationLoading(previousState, 'cancel');

    try {
      AppLogger.ui('Booking', 'Cancelling booking $bookingId');

      var result = await _bookingRepository.cancelBooking(bookingId, reason);
      result.when(
        success: (updatedBooking) {
          if (previousState is BookingsLoaded) {
            var updatedList = previousState.bookings.map((b) {
              return b.id == bookingId ? updatedBooking : b;
            }).toList();
            state = BookingsLoaded(updatedList, previousState.stats);
          } else if (previousState is BookingDetailLoaded &&
              previousState.booking.id == bookingId) {
            state = BookingDetailLoaded(updatedBooking);
          }
        },
        failure: (exception) => state = BookingError(exception.message),
      );
      return result;
    } catch (e, stackTrace) {
      AppLogger.apiError('CANCEL_BOOKING', 'booking', e,
          stackTrace: stackTrace);
      var exception = toAppException(e, stackTrace);
      state = BookingError(exception.message);
      return Result.failure(exception);
    }
  }

  // Update booking status (for admin/mechanic use)
  Future<Result<Booking>> updateBookingStatus(
    String bookingId,
    String status, {
    String? mechanicNotes,
    DateTime? confirmedDate,
    String? confirmedTime,
    String? cancellationReason,
  }) async {
    try {
      return await _bookingRepository.updateStatus(
        bookingId,
        status,
        mechanicNotes: mechanicNotes,
        confirmedDate: confirmedDate,
        confirmedTime: confirmedTime,
        cancellationReason: cancellationReason,
      );
    } catch (e, stackTrace) {
      AppLogger.apiError('UPDATE_BOOKING_STATUS', 'booking', e,
          stackTrace: stackTrace);
      return Result.failure(toAppException(e, stackTrace));
    }
  }

  // Refresh bookings
  Future<void> refresh(String userId) async {
    await loadBookings(userId);
  }
}

// Providers
final bookingStateProvider =
    StateNotifierProvider<BookingNotifier, BookingState>((ref) {
  var bookingRepository = ref.watch(bookingRepositoryProvider);
  return BookingNotifier(bookingRepository);
});

final userBookingsProvider = Provider<List<Booking>>((ref) {
  var bookingState = ref.watch(bookingStateProvider);
  return bookingState is BookingsLoaded ? bookingState.bookings : [];
});

final bookingStatsProvider = Provider<Map<String, int>>((ref) {
  var bookingState = ref.watch(bookingStateProvider);
  return bookingState is BookingsLoaded ? bookingState.stats : {};
});

final bookingLoadingProvider = Provider<bool>((ref) {
  var bookingState = ref.watch(bookingStateProvider);
  return bookingState is BookingLoading ||
      bookingState is BookingOperationLoading;
});

final bookingDetailProvider = Provider<Booking?>((ref) {
  var bookingState = ref.watch(bookingStateProvider);
  return bookingState is BookingDetailLoaded ? bookingState.booking : null;
});
