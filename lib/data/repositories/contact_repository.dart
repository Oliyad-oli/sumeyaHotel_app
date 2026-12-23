import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/services/supabase_error_mapper.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class ContactInquiryResult {
  final bool success;
  final String? error;

  const ContactInquiryResult({required this.success, this.error});
}

class FaqEntry {
  final String question;
  final String answer;

  const FaqEntry({required this.question, required this.answer});
}

class ContactRepository {
  const ContactRepository();

  Future<List<FaqEntry>> fetchFaqs() async {
    if (!SupabaseService.isInitialized) return const [];
    final rows = await SupabaseService.client
        .from('faqs')
        .select('question, answer, sort_order')
        .eq('is_published', true)
        .order('sort_order', ascending: true);

    return (rows as List).map((raw) {
      final row = raw as Map<String, dynamic>;
      return FaqEntry(
        question: (row['question'] as String?) ?? '',
        answer: (row['answer'] as String?) ?? '',
      );
    }).where((f) => f.question.isNotEmpty && f.answer.isNotEmpty).toList();
  }

  Future<ContactInquiryResult> submitInquiry({
    required String name,
    required String email,
    String? phone,
    String? subject,
    required String message,
  }) async {
    if (!SupabaseService.isInitialized) {
      return const ContactInquiryResult(success: true);
    }
    try {
      await SupabaseService.client.from('contact_inquiries').insert({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': (phone != null && phone.trim().isNotEmpty) ? phone.trim() : null,
        'subject': (subject != null && subject.trim().isNotEmpty) ? subject.trim() : null,
        'message': message.trim(),
        'status': 'new',
      });
      return const ContactInquiryResult(success: true);
    } catch (e) {
      return ContactInquiryResult(
        success: false,
        error: SupabaseErrorMapper.toUserMessage(
          e,
          fallback: 'Unable to send your message right now. Please try again.',
        ),
      );
    }
  }
}

final contactRepositoryProvider = Provider<ContactRepository>(
  (ref) => const ContactRepository(),
);
