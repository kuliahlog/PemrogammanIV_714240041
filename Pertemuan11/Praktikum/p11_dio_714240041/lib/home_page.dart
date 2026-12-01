import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'data_service.dart';
import 'user.dart';
import 'user_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _dataService = DataService();
  final _nameCtl = TextEditingController();
  final _jobCtl = TextEditingController();
  String _result = '-';
  List<User> _users = [];
  UserCreate? _userCreate;
  bool _isLoading = false;

  @override
  void dispose() {
    _dataService.close();
    _nameCtl.dispose();
    _jobCtl.dispose();
    super.dispose();
  }

  Future<void> _getUsers() => _runRequest(_dataService.getUsers, (response) {
    const encoder = JsonEncoder.withIndent('  ');
    _showResult('GET • 200 OK\n${encoder.convert(response)}');
  });

  Future<void> _postUser() async {
    final name = _nameCtl.text.trim();
    final job = _jobCtl.text.trim();
    if (name.isEmpty || job.isEmpty) {
      _displaySnackbar('Semua field harus diisi');
      return;
    }

    final postModel = UserCreate(name: name, job: job);
    await _runRequest(() => _dataService.postUser(postModel), (response) {
      _userCreate = response;
      _showResult('POST • 201 Created\n$response');
      _nameCtl.clear();
      _jobCtl.clear();
    });
  }

  Future<void> _putUser() async {
    final name = _nameCtl.text.trim();
    final job = _jobCtl.text.trim();
    if (name.isEmpty || job.isEmpty) {
      _displaySnackbar('Semua field harus diisi');
      return;
    }

    await _runRequest(() => _dataService.putUser('3', name, job), (response) {
      _showResult('PUT /users/3 • 200 OK\n$response');
      _nameCtl.clear();
      _jobCtl.clear();
    });
  }

  Future<void> _deleteUser() =>
      _runRequest(() => _dataService.deleteUser('4'), (response) {
        _showResult('DELETE /users/4 • 204 No Content\n$response');
      });

  Future<void> _getUserModel() =>
      _runRequest(_dataService.getUserModel, (users) {
        _users = users.toList();
        _result = _users.isEmpty ? 'Daftar pengguna kosong' : 'GET • 200 OK';
      }, failureMessage: 'Failed to get data');

  Future<void> _runRequest<T>(
    Future<T?> Function() request,
    void Function(T response) onSuccess, {
    String failureMessage = 'Request gagal. Cek koneksi atau API key ReqRes.',
  }) async {
    if (_isLoading) return;
    if (!_dataService.hasApiKey) {
      _displaySnackbar('Jalankan aplikasi dengan REQRES_API_KEY.');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    final response = await request();
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (response != null) onSuccess(response);
    });
    if (response == null) _displaySnackbar(failureMessage);
  }

  void _showResult(String result) {
    _users.clear();
    _result = result;
  }

  void _reset() {
    setState(() {
      _result = '-';
      _users.clear();
    });
  }

  void _displaySnackbar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('REST API (DIO)')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildField('Name', _nameCtl),
                    const SizedBox(height: 8),
                    _buildField('Job', _jobCtl),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildButton('GET', _getUsers)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildButton('POST', _postUser)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildButton('PUT', _putUser)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildButton('DELETE', _deleteUser)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildButton(
                            'Model Class User Example',
                            _getUserModel,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildButton('Reset', _reset),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Result',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_isLoading) const LinearProgressIndicator(),
                    Text(_result),
                  ],
                ),
              ),
              if (_users.isNotEmpty)
                SliverToBoxAdapter(child: _buildListUser()),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _hasilCard(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextField _buildField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      enabled: !_isLoading,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
        suffixIcon: IconButton(
          onPressed: controller.clear,
          tooltip: 'Clear $label',
          icon: const Icon(Icons.clear),
        ),
      ),
    );
  }

  ElevatedButton _buildButton(String label, VoidCallback action) {
    return ElevatedButton(
      onPressed: _isLoading ? null : action,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  Widget _buildListUser() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          child: ListTile(
            leading: ClipOval(
              child: Image.network(
                user.avatar,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                errorBuilder: (_, _, _) =>
                    const CircleAvatar(radius: 20, child: Icon(Icons.person)),
              ),
            ),
            title: Text('${user.firstName} ${user.lastName}'),
            subtitle: Text(user.email),
          ),
        );
      },
    );
  }

  Widget _hasilCard() {
    final created = _userCreate;
    return created == null
        ? const Text('no data')
        : UserCard(usrCreate: created);
  }
}
