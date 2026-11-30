import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/portfolio_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _institutionController = TextEditingController();
  final TextEditingController _degreeController = TextEditingController();
  final TextEditingController _fieldController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _pickDate(TextEditingController controller) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final education = Education(
        institution: _institutionController.text.trim(),
        degree: _degreeController.text.trim(),
        fieldOfStudy: _fieldController.text.trim(),
        startDate: _startDateController.text.trim(),
        endDate: _endDateController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      final createdEducation = await context.read<ApiClient>().createEducation(
        education,
        token: token,
      );
      if (!mounted) return;

      final viewList = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Education added successfully!'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _summaryRow('Institution', createdEducation.institution),
                _summaryRow('Degree', createdEducation.degree),
                _summaryRow('Field of Study', createdEducation.fieldOfStudy),
                _summaryRow('Start Date', createdEducation.startDate),
                _summaryRow('End Date', createdEducation.endDate),
                _summaryRow(
                  'Description',
                  createdEducation.description.isEmpty
                      ? '—'
                      : createdEducation.description,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('View Education'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      _resetForm();
      if (viewList == true) {
        await Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(builder: (_) => const EducationListScreen()),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await _handleExpiredSession(authState);
      } else if (error.statusCode == null) {
        _showError('Could not connect to the API server. Check the API URL.');
      } else {
        _showError('Could not save education (HTTP ${error.statusCode}).');
      }
    } on FormatException {
      if (mounted) {
        _showError('The API returned an invalid education response.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _handleExpiredSession(AuthState authState) async {
    String? logoutFailure;
    try {
      await authState.logout();
    } on ApiException catch (error) {
      logoutFailure = error.statusCode == null
          ? ' The server could not revoke the expired token.'
          : ' Token revocation failed (HTTP ${error.statusCode}).';
    }

    if (!mounted) return;
    _showError('Session expired. Please log in again.$logoutFailure');
    await ensureLoggedIn(context);
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _institutionController.clear();
    _degreeController.clear();
    _fieldController.clear();
    _startDateController.clear();
    _endDateController.clear();
    _descriptionController.clear();
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Education',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const PortfolioDrawer(currentPage: 'add_education'),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Education Details',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('institution-field'),
                    controller: _institutionController,
                    decoration: const InputDecoration(
                      labelText: 'Institution',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.school),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Institution is required.';
                      }
                      if (value.trim().length > 100) {
                        return 'Institution name cannot exceed 100 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('degree-field'),
                    controller: _degreeController,
                    decoration: const InputDecoration(
                      labelText: 'Degree',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Degree is required.';
                      }
                      if (value.trim().length > 80) {
                        return 'Degree cannot exceed 80 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('field-of-study-field'),
                    controller: _fieldController,
                    decoration: const InputDecoration(
                      labelText: 'Field of Study',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.book),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Field of study is required.';
                      }
                      if (value.trim().length > 80) {
                        return 'Field of study cannot exceed 80 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('start-date-field'),
                    controller: _startDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Start Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: () => _pickDate(_startDateController),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Start date is required.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('end-date-field'),
                    controller: _endDateController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'End Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.event),
                    ),
                    onTap: () => _pickDate(_endDateController),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'End date is required.';
                      }

                      final startDate = DateTime.tryParse(
                        _startDateController.text,
                      );
                      final endDate = DateTime.tryParse(value);

                      if (startDate == null || endDate == null) {
                        return 'Please select valid dates.';
                      }

                      if (endDate.isBefore(startDate)) {
                        return 'End date cannot be earlier than start date.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.notes),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submitForm,
                    icon: const Icon(Icons.save),
                    label: _isSubmitting
                        ? const Text('Saving...')
                        : const Text('Save'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
