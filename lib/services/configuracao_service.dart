import 'package:shared_preferences/shared_preferences.dart';

class ConfiguracaoService {
  ConfiguracaoService(this._preferencias);

  static const String _chaveEndereco = 'estudos:correcao:endereco';
  static const String _chaveSenha = 'estudos:correcao:senha';
  static const String enderecoPadrao = String.fromEnvironment(
    'CORRECAO_URL',
    defaultValue: '',
  );

  final SharedPreferences _preferencias;

  String get endereco =>
      _preferencias.getString(_chaveEndereco) ?? enderecoPadrao;

  String get senha => _preferencias.getString(_chaveSenha) ?? '';

  bool get configurado => endereco.isNotEmpty && senha.isNotEmpty;

  Future<void> guardar({
    required String endereco,
    required String senha,
  }) async {
    await _preferencias.setString(_chaveEndereco, endereco.trim());
    await _preferencias.setString(_chaveSenha, senha.trim());
  }

  Future<void> limpar() async {
    await _preferencias.remove(_chaveEndereco);
    await _preferencias.remove(_chaveSenha);
  }
}
