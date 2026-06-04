import 'package:ecotaqa/models/bill.dart';

/// Pure parsing helpers that turn OCR text into specific values.
///
/// These are heuristics and should be tuned against real NEPCO/EDCO bill layouts
/// and your specific meter display style.
class BillMeterExtractionService {
  /// Extracts the *total amount* (JOD) from bill OCR text.
  double? extractTotalAmountJod(String text) {
    final normalized = _normalize(text);

    // Common patterns: "Total", "Amount Due", "المجموع", "اجمالي"
    final labeled = RegExp(
      r'(amount\s*due|total\s*amount|total|المجموع|اجمالي|الإجمالي)\s*[:\-]?\s*(\d+(?:\.\d{1,3})?)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (labeled != null) {
      return double.tryParse(labeled.group(2)!);
    }

    // Fallback: nearest number to JOD/JD/دينار
    final currency = RegExp(
      r'(?:jod|\bjd\b|دينار)\s*[:\-]?\s*(\d+(?:\.\d{1,3})?)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (currency != null) {
      return double.tryParse(currency.group(1)!);
    }

    return null;
  }

  /// Extracts kWh consumption from bill OCR text.
  double? extractConsumptionKwhFromBill(String text) {
    final normalized = _normalize(text);

    // Try patterns like: "xxx kWh".
    final kwh = RegExp(
      r'(\d+(?:\.\d+)?)\s*(kwh|kw\s*h|كيلو\s*واط\s*ساعة|كيلوواط\s*ساعة)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (kwh != null) return double.tryParse(kwh.group(1)!);

    // Sometimes bills show "Consumption" label.
    final labeled = RegExp(
      r'(consumption|usage|الاستهلاك)\s*[:\-]?\s*(\d+(?:\.\d+)?)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (labeled != null) return double.tryParse(labeled.group(2)!);

    return null;
  }

  /// Extracts the meter reading number from meter OCR text.
  ///
  /// We assume the meter screen mostly shows digits; we pick the longest
  /// reasonable digit sequence.
  int? extractMeterReading(String text) {
    final normalized = _normalize(text);

    // Keep digit sequences of length 3..8 (tune as needed).
    final matches = RegExp(r'\b\d{3,8}\b').allMatches(normalized).toList();
    if (matches.isEmpty) return null;

    // Choose the longest; if tie, choose the last (often current reading appears later).
    matches.sort((a, b) {
      final la = a.group(0)!.length;
      final lb = b.group(0)!.length;
      if (la != lb) return la.compareTo(lb);
      return a.start.compareTo(b.start);
    });

    final selected = matches.last.group(0)!;
    return int.tryParse(selected);
  }

  /// Computes monthly kWh from current/previous meter readings.
  ///
  /// Returns null if readings invalid (negative usage).
  double? computeMonthlyKwh({required int previous, required int current}) {
    final diff = current - previous;
    if (diff < 0) return null;
    return diff.toDouble();
  }

  /// Build an OCR result object for a bill based on text parsing.
  BillOcrResult billOcrResultFromText(String text) {
    return BillOcrResult(
      consumptionKWh: extractConsumptionKwhFromBill(text),
      amountJOD: extractTotalAmountJod(text),
      // Dates are still manual entry for now (reliable date parsing needs bill samples)
      billingPeriodStart: null,
      billingPeriodEnd: null,
      customerId: null,
      meterNumber: null,
    );
  }

  String _normalize(String text) {
    return text
        .replaceAll('\u200f', '')
        .replaceAll('\u200e', '')
        .replaceAll(',', '')
        .replaceAll('،', '')
        .trim();
  }
}

