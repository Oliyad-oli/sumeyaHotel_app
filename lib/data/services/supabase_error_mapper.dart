import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Maps Supabase, authentication, and network exceptions into safe,
/// user-friendly messages without exposing raw SQL details or stack traces.
class SupabaseErrorMapper {
  SupabaseErrorMapper._();

  static String toUserMessage(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    debugPrint('SupabaseErrorMapper: ${error.runtimeType}: $error');

    if (error is TimeoutException) {
      return 'Request timed out. Please check your connection and try again.';
    }

    if (error is AuthException) {
      final lower = error.message.toLowerCase();
      if (lower.contains('invalid login credentials')) {
        return 'Invalid email or password.';
      }
      if (lower.contains('email not confirmed')) {
        return 'Please confirm your email address before signing in.';
      }
      if (lower.contains('user already registered')) {
        return 'An account with this email is already registered.';
      }
      if (lower.contains('password')) {
        return error.message.trim();
      }
      if (lower.contains('jwt') || lower.contains('expired')) {
        return 'Your session has expired. Please sign in again.';
      }
      if (lower.contains('rate limit')) {
        return 'Too many attempts. Please wait a moment and try again.';
      }
      return fallback;
    }

    if (error is PostgrestException) {
      final message = error.message.trim();
      final lower = message.toLowerCase();
      if (error.code == '42501' || lower.contains('unauthorized') || lower.contains('permission denied')) {
        return 'You do not have permission to perform this action.';
      }
      if (error.code == '23P01' || lower.contains('no rooms available') || lower.contains('overlap')) {
        return 'No rooms are available for the selected dates.';
      }
      if (error.code == '23505') {
        return 'This record already exists. Please try again.';
      }
      if (lower.contains('authentication required')) {
        return 'Please sign in to continue.';
      }
      if (lower.contains('invalid booking period') ||
          lower.contains('invalid check-in date') ||
          lower.contains('guest count') ||
          lower.contains('each reservation currently allocates') ||
          lower.contains('cancellation reason') ||
          lower.contains('already cancelled') ||
          lower.contains('cannot cancel') ||
          lower.contains('menu item') ||
          lower.contains('unavailable')) {
        return message;
      }
      return fallback;
    }

    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('network')) {
      return 'No internet connection. Please check your network and try again.';
    }

    return fallback;
  }
}
