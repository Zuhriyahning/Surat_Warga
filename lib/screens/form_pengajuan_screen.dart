import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

class FormPengajuanScreen extends StatefulWidget {
  final String jenisSurat;
  final String kodeSurat;

  const FormPengajuanScreen({
    super.key,
    required this.jenisSurat,
    required this.kodeSurat,
  });

  @override
  State<FormPengajuanScreen> createState() => _FormPengajuanScreenState();
}

class _FormPengajuanScreenState extends State<FormPengajuanScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers untuk data utama
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _namaLengkapController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _nomorTeleponController = TextEditingController();
  final TextEditingController _keperluanSuratController =
      TextEditingController();
  final TextEditingController _nomorSuratController =
      TextEditingController();

  // Controllers untuk data tambahan (sesuai kode_surat)
  final TextEditingController _namaUsahaController = TextEditingController();
  final TextEditingController _jenisUsahaController = TextEditingController();
  final TextEditingController _lokasiUsahaController = TextEditingController();
  final TextEditingController _namaAlmController = TextEditingController();
  final TextEditingController _tanggalKematianController =
      TextEditingController();

  // Variables untuk file/lampiran
  PlatformFile? _ktpFile;
  PlatformFile? _kkFile;
  PlatformFile? _pendukungFile;

  bool _isLoading = false; // Untuk indikator loading

  @override
  void dispose() {
    _nikController.dispose();
    _namaLengkapController.dispose();
    _alamatController.dispose();
    _nomorTeleponController.dispose();
    _keperluanSuratController.dispose();
    _nomorSuratController.dispose();
    _namaUsahaController.dispose();
    _jenisUsahaController.dispose();
    _lokasiUsahaController.dispose();
    _namaAlmController.dispose();
    _tanggalKematianController.dispose();
    super.dispose();
  }

  Future<void> _pickFile(
      {required String type, required Function(PlatformFile?) onFilePicked}) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null && result.files.single.bytes != null) {
      onFilePicked(result.files.single);
    } else {
      onFilePicked(null);
    }
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      // Validasi file ketika form tidak valid
      if (_ktpFile == null) {
        _showError('File KTP wajib diunggah.');
      } else if (_kkFile == null) {
        _showError('File KK wajib diunggah.');
      }
      return;
    }

    // Validasi tambahan untuk file yang wajib
    if (_ktpFile == null) {
      _showError('File KTP wajib diunggah.');
      return;
    }
    if (_kkFile == null) {
      _showError('File KK wajib diunggah.');
      return;
    }

    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    try {
      var uri = Uri.parse('http://127.0.0.1:8000/api/surats');
      var request = http.MultipartRequest('POST', uri);

      final authService = Provider.of<AuthService>(context, listen: false);
      final String? token = authService.token;
      final int? userId = authService.userId;

      if (token == null || token.isEmpty) {
        _showError('Autentikasi diperlukan. Silakan login kembali.');
        return;
      }

      if (userId == null) {
        _showError('ID Pengguna tidak ditemukan. Silakan login kembali.');
        return;
      }

      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });
      
      // Kirim data utama dan tambahan sebagai field terpisah
      request.fields['user_id'] = userId.toString();
      request.fields['jenis_surat'] = widget.jenisSurat;
      request.fields['kode_surat'] = widget.kodeSurat;

      // Kirim data inti
      request.fields['nik'] = _nikController.text;
      request.fields['nama_lengkap'] = _namaLengkapController.text;
      request.fields['alamat_lengkap'] = _alamatController.text;
      request.fields['nomor_telepon'] = _nomorTeleponController.text;
      request.fields['perihal'] = _keperluanSuratController.text;
      request.fields['nomor_surat'] = _nomorSuratController.text;
      
      // Tambahkan data tambahan spesifik surat
      if (widget.kodeSurat == 'SKU') {
        request.fields['nama_usaha'] = _namaUsahaController.text;
        request.fields['jenis_usaha'] = _jenisUsahaController.text;
        request.fields['lokasi_usaha'] = _lokasiUsahaController.text;
      } else if (widget.kodeSurat == 'SKK') {
        request.fields['nama_alm'] = _namaAlmController.text;
        request.fields['tanggal_kematian'] = _tanggalKematianController.text;
      }

      // Tambahkan file ke request menggunakan fromBytes()
      if (_ktpFile != null && _ktpFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file_ktp',
            _ktpFile!.bytes!,
            filename: _ktpFile!.name,
          ),
        );
      }
      if (_kkFile != null && _kkFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file_kk',
            _kkFile!.bytes!,
            filename: _kkFile!.name,
          ),
        );
      }
      if (_pendukungFile != null && _pendukungFile!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file_pendukung',
            _pendukungFile!.bytes!,
            filename: _pendukungFile!.name,
          ),
        );
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccess();
        _clearForm();
      } else {
        String errorMessage = 'Gagal mengirim pengajuan.';
        try {
          var decodedBody = jsonDecode(responseBody);
          if (decodedBody is Map && decodedBody.containsKey('message')) {
            errorMessage = decodedBody['message'];
            if (decodedBody.containsKey('errors') && decodedBody['errors'] is Map) {
              decodedBody['errors'].forEach((key, value) {
                errorMessage += '\n- $key: ${value.join(', ')}';
              });
            }
          } else {
            errorMessage += ' Kode: ${response.statusCode}. Detail: $responseBody';
          }
        } catch (e) {
          errorMessage += ' Kode: ${response.statusCode}. Detail: $responseBody';
        }
        _showError(errorMessage);
      }
    } catch (e) {
      _showError('Terjadi kesalahan saat mengirim data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pengajuan Terkirim'),
        content: Text('Surat ${widget.jenisSurat} berhasil diajukan.'),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _nikController.clear();
    _namaLengkapController.clear();
    _alamatController.clear();
    _nomorTeleponController.clear();
    _keperluanSuratController.clear();
    _nomorSuratController.clear();
    _namaUsahaController.clear();
    _jenisUsahaController.clear();
    _lokasiUsahaController.clear();
    _namaAlmController.clear();
    _tanggalKematianController.clear();
    setState(() {
      _ktpFile = null;
      _kkFile = null;
      _pendukungFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF3D90D7);

    return Scaffold(
      appBar: AppBar(
        title: Text('Form Pengajuan ${widget.jenisSurat}'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const Text(
                      'Mohon lengkapi data di bawah ini untuk pengajuan surat.',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    _buildTextFormField(
                        _nikController, 'NIK (16 digit)', Icons.credit_card,
                        isNumber: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'NIK tidak boleh kosong';
                          }
                          if (value.length != 16 || !RegExp(r'^[0-9]+$').hasMatch(value)) {
                            return 'NIK harus 16 digit angka';
                          }
                          return null;
                        }),
                    _buildTextFormField(
                        _namaLengkapController, 'Nama Lengkap', Icons.person),
                    _buildTextFormField(
                        _alamatController, 'Alamat Lengkap', Icons.location_on,
                        maxLines: 3),
                    _buildTextFormField(
                        _nomorTeleponController, 'Nomor Telepon', Icons.phone,
                        isNumber: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nomor Telepon tidak boleh kosong';
                          }
                          if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                            return 'Nomor Telepon hanya boleh angka';
                          }
                          return null;
                        }),
                    _buildTextFormField(_keperluanSuratController, 'Keperluan Surat',
                        Icons.description,
                        maxLines: 3),
                    _buildTextFormField(
                        _nomorSuratController, 'Nomor Surat (Opsional)', Icons.receipt_long,
                        validator: (value) => null),
                    const SizedBox(height: 16),
                    const Divider(),

                    if (widget.kodeSurat == 'SKU') ...[
                      const Text('Detail Usaha:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      _buildTextFormField(
                          _namaUsahaController, 'Nama Usaha', Icons.store),
                      _buildTextFormField(
                          _jenisUsahaController, 'Jenis Usaha', Icons.category),
                      _buildTextFormField(
                          _lokasiUsahaController, 'Lokasi Usaha', Icons.place,
                          maxLines: 2),
                      const Divider(),
                    ],

                    if (widget.kodeSurat == 'SKK') ...[
                      const Text('Detail Almarhum:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      _buildTextFormField(
                          _namaAlmController, 'Nama Almarhum/ah', Icons.person_off),
                      TextFormField(
                        controller: _tanggalKematianController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Tanggal Kematian (DD-MM-YYYY)',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          prefixIcon:
                              const Icon(Icons.calendar_today, color: primaryColor),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: primaryColor, width: 2),
                          ),
                        ),
                        onTap: () async {
                          FocusScope.of(context).unfocus();
                          final DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (pickedDate != null) {
                            _tanggalKematianController.text =
                                DateFormat('dd-MM-yyyy').format(pickedDate);
                          }
                        },
                        validator: (value) => value == null || value.isEmpty
                            ? 'Tanggal kematian tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                    ],

                    const Text('Lampiran Dokumen:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildFilePicker(
                      label: 'Upload File KTP (jpg, jpeg, png, pdf) *',
                      file: _ktpFile,
                      onPressed: () async {
                        await _pickFile(
                          type: 'ktp',
                          onFilePicked: (file) {
                            setState(() {
                              _ktpFile = file;
                            });
                          },
                        );
                      },
                    ),
                    _buildFilePicker(
                      label: 'Upload File KK (jpg, jpeg, png, pdf) *',
                      file: _kkFile,
                      onPressed: () async {
                        await _pickFile(
                          type: 'kk',
                          onFilePicked: (file) {
                            setState(() {
                              _kkFile = file;
                            });
                          },
                        );
                      },
                    ),
                    _buildFilePicker(
                      label: 'Upload File Pendukung (jpg, jpeg, png, pdf) (Opsional)',
                      file: _pendukungFile,
                      onPressed: () async {
                        await _pickFile(
                          type: 'pendukung',
                          onFilePicked: (file) {
                            setState(() {
                              _pendukungFile = file;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    _buildSubmitButton(primaryColor),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSubmitButton(Color primaryColor) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _submitForm,
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            )
          : const Icon(Icons.send),
      label: Text(_isLoading ? 'Mengirim...' : 'Ajukan Surat'),
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 3,
      ),
    );
  }

  Widget _buildTextFormField(
      TextEditingController controller,
      String label,
      IconData icon, {
      bool isNumber = false,
      int maxLines = 1,
      String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF3D90D7)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF3D90D7), width: 2),
          ),
        ),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        validator: validator ??
            (value) =>
                value == null || value.isEmpty ? '$label tidak boleh kosong' : null,
      ),
    );
  }

  Widget _buildFilePicker({
    required String label,
    PlatformFile? file,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPressed,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: label,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.attach_file, color: Color(0xFF3D90D7)),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF3D90D7), width: 2),
                  ),
                  errorText: (label.contains('*') && file == null && _formKey.currentState?.validate() == false)
                      ? 'File ini wajib diunggah.'
                      : null,
                ),
                child: Text(
                  file != null ? file.name : 'Pilih File',
                  style: TextStyle(
                    color: file != null ? Colors.black : Colors.grey[600],
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          if (file != null)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.red),
              onPressed: () {
                setState(() {
                  if (label.contains('KTP')) {
                    _ktpFile = null;
                  } else if (label.contains('KK')) {
                    _kkFile = null;
                  } else if (label.contains('Pendukung')) {
                    _pendukungFile = null;
                  }
                });
              },
            ),
        ],
      ),
    );
  }
}