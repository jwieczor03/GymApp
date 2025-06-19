import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gymapp/models/scheduled_workout.dart';
import 'package:gymapp/pages/add_scheduled_workout_page.dart';
import 'package:gymapp/pages/welcome_page.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:gymapp/providers/schedule_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  Future<void> _generateAndShowPdf(
    BuildContext context,
    List<ScheduledWorkout> workouts,
    DateTime startDate,
    DateTime endDate,
    String title,
  ) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: const Center(child: CircularProgressIndicator()),
      ),
    );

    try {
      // Filter and sort workouts
      final filteredWorkouts = workouts.where((workout) {
        return workout.scheduledDate
                .isAfter(startDate.subtract(const Duration(days: 1))) &&
            workout.scheduledDate
                .isBefore(endDate.add(const Duration(days: 1)));
      }).toList()
        ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

      if (filteredWorkouts.isEmpty) {
        throw Exception('No workouts found in the selected date range');
      }

      // Load custom font
      final font = await PdfGoogleFonts.robotoRegular();
      if (font == null) {
        throw Exception('Failed to load font');
      }

      // Create PDF document
      final pdf = pw.Document();
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(
                  level: 0,
                  child: pw.Text(
                    title,
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      font: font,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Workout Plan from ${DateFormat('MMM d, y').format(startDate)} to ${DateFormat('MMM d, y').format(endDate)}',
                  style: pw.TextStyle(fontSize: 16, font: font),
                ),
                pw.SizedBox(height: 20),
                pw.ListView.builder(
                  itemCount: filteredWorkouts.length,
                  itemBuilder: (context, index) {
                    final workout = filteredWorkouts[index];
                    return pw.Container(
                      margin: const pw.EdgeInsets.only(bottom: 15),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            '${DateFormat('EEEE, MMMM d').format(workout.scheduledDate)} at ${DateFormat('h:mm a').format(workout.scheduledDate)}',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              font: font,
                            ),
                          ),
                          pw.SizedBox(height: 5),
                          pw.Text(
                            workout.workoutName,
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                              font: font,
                            ),
                          ),
                          pw.SizedBox(height: 10),
                          pw.Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: workout.exercises.map((exercise) {
                              return pw.Container(
                                padding: const pw.EdgeInsets.all(5),
                                decoration: pw.BoxDecoration(
                                  border: pw.Border.all(color: PdfColors.grey),
                                  borderRadius: pw.BorderRadius.circular(5),
                                ),
                                child: pw.Text(
                                  '${exercise.name} - ${exercise.sets}x${exercise.reps} ${exercise.weight}',
                                  style: pw.TextStyle(font: font),
                                ),
                              );
                            }).toList(),
                          ),
                          pw.Divider(),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      );

      // Get downloads directory
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access storage directory');
      }

      // Create file path
      final filePath = '${directory.path}/$title.pdf';
      final file = File(filePath);

      // Save PDF
      await file.writeAsBytes(await pdf.save());

      // Verify file was created
      if (!await file.exists()) {
        throw Exception('Failed to create PDF file');
      }

      // Close loading dialog
      navigator.pop();

      // Show success message
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('PDF saved to ${directory.path}'),
          action: SnackBarAction(
            label: 'OPEN',
            onPressed: () async {
              await OpenFile.open(filePath);
            },
          ),
        ),
      );
    } catch (e, stackTrace) {
      navigator.pop();
      debugPrint('PDF Generation Error: $e');
      debugPrint('Stack Trace: $stackTrace');

      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  void _showGeneratePlanDialog(
      BuildContext context, List<ScheduledWorkout> workouts) {
    DateTime? startDate;
    DateTime? endDate;
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text(
                'Generate Workout Plan',
                style: TextStyle(color: Colors.white),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Plan Title',
                        labelStyle: TextStyle(color: Colors.grey[400]),
                        filled: true,
                        fillColor: Colors.grey[800],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      title: Text(
                        startDate == null
                            ? 'Select Start Date'
                            : DateFormat('MMM d, y').format(startDate!),
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing:
                          const Icon(Icons.calendar_today, color: Colors.white),
                      tileColor: Colors.grey[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: Colors.blue,
                                  onPrimary: Colors.white,
                                  surface: Colors.grey,
                                  onSurface: Colors.white,
                                ),
                                dialogBackgroundColor: Colors.grey[900],
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (pickedDate != null) {
                          setState(() => startDate = pickedDate);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      title: Text(
                        endDate == null
                            ? 'Select End Date'
                            : DateFormat('MMM d, y').format(endDate!),
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing:
                          const Icon(Icons.calendar_today, color: Colors.white),
                      tileColor: Colors.grey[800],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: Colors.blue,
                                  onPrimary: Colors.white,
                                  surface: Colors.grey,
                                  onSurface: Colors.white,
                                ),
                                dialogBackgroundColor: Colors.grey[900],
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (pickedDate != null) {
                          setState(() => endDate = pickedDate);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:
                      Text('Cancel', style: TextStyle(color: Colors.grey[400])),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (startDate == null ||
                        endDate == null ||
                        titleController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all fields'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (startDate!.isAfter(endDate!)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Start date must be before end date'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    await _generateAndShowPdf(
                      context,
                      workouts,
                      startDate!,
                      endDate!,
                      titleController.text,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Generate',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, scheduleProvider, child) {
        final scheduledWorkouts = scheduleProvider.scheduledWorkouts;

        return Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(
            title: const Text('Schedule Workouts',
                style: TextStyle(color: Colors.white)),
            backgroundColor: Colors.grey[900],
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const WelcomePage()),
                );
              },
            ),
            actions: [
              if (scheduledWorkouts.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.picture_as_pdf),
                  onPressed: () =>
                      _showGeneratePlanDialog(context, scheduledWorkouts),
                  tooltip: 'Generate PDF Plan',
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddScheduledWorkoutPage(),
                ),
              );
            },
            backgroundColor: Colors.blue[800],
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: scheduledWorkouts.isEmpty
              ? Center(
                  child: Text(
                    'No scheduled workouts',
                    style: TextStyle(color: Colors.grey[400], fontSize: 18),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: scheduledWorkouts.length,
                  itemBuilder: (context, index) {
                    final workout = scheduledWorkouts[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          workout.workoutName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Text(
                              DateFormat('EEEE, MMMM d, y - h:mm a')
                                  .format(workout.scheduledDate),
                              style: TextStyle(
                                color: Colors.grey[300],
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: workout.exercises
                                  .take(3)
                                  .map(
                                    (exercise) => Chip(
                                      backgroundColor:
                                          Colors.blue[800]!.withOpacity(0.6),
                                      label: Text(
                                        exercise.name,
                                        style: const TextStyle(
                                            color: Colors.white),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            if (workout.exercises.length > 3)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '+ ${workout.exercises.length - 3} more exercises',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            scheduleProvider.removeScheduledWorkout(workout.id);
                          },
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
