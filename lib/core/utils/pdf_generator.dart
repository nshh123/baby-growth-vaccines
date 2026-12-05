import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../models/child_profile.dart';
import '../../models/vaccine_dose.dart';
import '../../models/growth_record.dart';

class ClinicPdfGenerator {
  static Future<Uint8List> generateClinicSummaryPdf({
    required ChildProfile child,
    required List<VaccineDose> vaccines,
    required List<GrowthRecord> measurements,
    required String caregiverName,
  }) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy');

    final givenVaccines = vaccines.where((v) => v.isGiven).toList();
    final pendingVaccines = vaccines.where((v) => !v.isGiven).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'REPUBLIC OF RWANDA - MINISTRY OF HEALTH',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey700,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'EPI Child Health & Immunization Record',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.teal800,
                      ),
                    ),
                    pw.Text(
                      'Official Pediatric Growth & Vaccine Summary Certificate',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.teal50,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: PdfColors.teal300),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Card No: ${child.clinicCardNumber}',
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.teal900,
                        ),
                      ),
                      pw.Text(
                        'Issued: ${dateFormat.format(DateTime.now())}',
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            pw.Divider(thickness: 1.5, color: PdfColors.teal600),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Child Full Name: ${child.name}',
                        style: pw.TextStyle(
                          fontSize: 11,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Gender: ${child.gender}  |  Blood Group: ${child.bloodGroup}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Date of Birth: ${dateFormat.format(child.dateOfBirth)} (${child.formattedAge})',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Birth Weight: ${child.birthWeight} kg',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Birth Length: ${child.birthHeight} cm',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        'Known Allergies: ${child.allergies}',
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              '1. Completed Immunizations (${givenVaccines.length} Doses Given)',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.teal900,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: [
                'Vaccine',
                'Target Disease',
                'Age Dose',
                'Date Administered',
                'Clinic / Facility',
              ],
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.symmetric(
                vertical: 4,
                horizontal: 6,
              ),
              data: givenVaccines
                  .map(
                    (v) => [
                      v.name,
                      v.diseaseTarget,
                      v.ageLabel,
                      v.dateAdministered != null
                          ? dateFormat.format(v.dateAdministered!)
                          : '-',
                      v.clinicName ?? 'Accredited EPI Center',
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              '2. Upcoming Scheduled Doses (${pendingVaccines.length} Remaining)',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.teal900,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: [
                'Vaccine',
                'Target Disease',
                'Scheduled Age',
                'Target Date',
                'Status',
              ],
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.grey800,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.symmetric(
                vertical: 4,
                horizontal: 6,
              ),
              data: pendingVaccines.take(6).map((v) {
                final target = v.targetDate(child.dateOfBirth);
                final status = v.statusFor(child.dateOfBirth);
                return [
                  v.name,
                  v.diseaseTarget,
                  v.ageLabel,
                  dateFormat.format(target),
                  status == VaccineStatus.dueSoon ? 'DUE SOON' : 'PENDING',
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              '3. Growth Monitoring History (Weight & Height)',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.teal900,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: [
                'Visit Date',
                'Weight (kg)',
                'Height (cm)',
                'Head Circ. (cm)',
                'Pediatrician / Parent Notes',
              ],
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal700),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellPadding: const pw.EdgeInsets.symmetric(
                vertical: 4,
                horizontal: 6,
              ),
              data: measurements
                  .map(
                    (m) => [
                      dateFormat.format(m.date),
                      '${m.weight.toStringAsFixed(2)} kg',
                      '${m.height.toStringAsFixed(1)} cm',
                      m.headCircumference != null
                          ? '${m.headCircumference!.toStringAsFixed(1)} cm'
                          : '-',
                      m.notes ?? 'Routine evaluation',
                    ],
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 24),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Caregiver: $caregiverName',
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    pw.Text(
                      'Verified Cloud Firestore Record - BabyCare EPI Rwanda',
                      style: const pw.TextStyle(
                        fontSize: 7,
                        color: PdfColors.grey600,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'Official Clinic Stamp & Signature',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 25),
                    pw.Container(
                      width: 140,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> printOrShareSummary({
    required ChildProfile child,
    required List<VaccineDose> vaccines,
    required List<GrowthRecord> measurements,
    required String caregiverName,
  }) async {
    final pdfBytes = await generateClinicSummaryPdf(
      child: child,
      vaccines: vaccines,
      measurements: measurements,
      caregiverName: caregiverName,
    );
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'BabyCare_Clinic_Summary_${child.name.replaceAll(' ', '_')}.pdf',
    );
  }
}
