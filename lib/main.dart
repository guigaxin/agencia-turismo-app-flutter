import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String baseUrl = 'http://10.0.2.2:3000/pacotes';

void main() {
  runApp(const AgenciaTurismoApp());
}

class AgenciaTurismoApp extends StatelessWidget {
  const AgenciaTurismoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Agência de Turismo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF0F4F4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF004D40),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFB2DFDB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFB2DFDB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF00695C), width: 2),
          ),
        ),
      ),
      home: const TelaListaPacotes(),
    );
  }
}

class Pacote {
  final dynamic id;
  final String destino;
  final String transporte;
  final double preco;

  Pacote({
    this.id,
    required this.destino,
    required this.transporte,
    required this.preco,
  });

  factory Pacote.fromJson(Map<String, dynamic> json) {
    return Pacote(
      id: json['id'],
      destino: json['destino']?.toString() ?? '',
      transporte: json['transporte']?.toString() ?? '',
      preco: double.tryParse(json['preco'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destino': destino,
      'transporte': transporte,
      'preco': preco,
    };
  }
}

class TelaListaPacotes extends StatefulWidget {
  const TelaListaPacotes({super.key});

  @override
  State<TelaListaPacotes> createState() => _TelaListaPacotesState();
}

class _TelaListaPacotesState extends State<TelaListaPacotes> {
  List<Pacote> _pacotes = [];
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _carregarPacotes();
  }

  void _mostrarAviso(String mensagem, {bool erro = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red.shade700 : const Color(0xFF00695C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _carregarPacotes() async {
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final List<dynamic> dados = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _pacotes = dados.map((item) => Pacote.fromJson(item)).toList();
          _carregando = false;
        });
      } else {
        setState(() {
          _mensagemErro = 'Falha ao carregar pacotes (HTTP ${response.statusCode}).';
          _carregando = false;
        });
      }
    } catch (e) {
      setState(() {
        _mensagemErro = 'Não foi possível conectar à API em $baseUrl.';
        _carregando = false;
      });
    }
  }

  Future<void> _excluirPacote(Pacote pacote) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover pacote'),
        content: Text('Deseja excluir o pacote para "${pacote.destino}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/${pacote.id}'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 204) {
        _mostrarAviso('Pacote removido com sucesso.');
        await _carregarPacotes();
      } else {
        _mostrarAviso(
          'Erro ao excluir pacote (HTTP ${response.statusCode}).',
          erro: true,
        );
      }
    } catch (e) {
      _mostrarAviso('Falha de comunicação com a API ao excluir.', erro: true);
    }
  }

  Future<void> _abrirFormulario({Pacote? pacote}) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TelaFormularioPacote(pacote: pacote),
      ),
    );

    if (resultado == true) {
      await _carregarPacotes();
    }
  }

  String _formatarPreco(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  IconData _iconeTransporte(String transporte) {
    final t = transporte.toLowerCase();
    if (t.contains('avi') || t.contains('aér') || t.contains('aer') || t.contains('voo')) {
      return Icons.flight_takeoff;
    }
    if (t.contains('ônib') || t.contains('onib') || t.contains('rodov')) {
      return Icons.directions_bus;
    }
    if (t.contains('navio') || t.contains('cruz') || t.contains('barco')) {
      return Icons.directions_boat;
    }
    if (t.contains('trem')) {
      return Icons.train;
    }
    return Icons.luggage;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              'Agência de Turismo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
            ),
            Text(
              'Catálogo de Pacotes',
              style: TextStyle(fontSize: 12, color: Color(0xFFB2DFDB)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar lista',
            onPressed: _carregarPacotes,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF00695C),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pacotes disponíveis: ${_pacotes.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFB300),
                    foregroundColor: const Color(0xFF1B1B1B),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  onPressed: () => _abrirFormulario(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Novo Pacote',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _construirCorpo(),
          ),
        ],
      ),
    );
  }

  Widget _construirCorpo() {
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_mensagemErro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 54, color: Colors.red.shade400),
              const SizedBox(height: 12),
              Text(
                _mensagemErro!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _carregarPacotes,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pacotes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.explore_off, size: 54, color: Colors.teal.shade300),
            const SizedBox(height: 12),
            const Text(
              'Nenhum pacote cadastrado no momento.',
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregarPacotes,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: _pacotes.length,
        itemBuilder: (context, index) {
          final pacote = _pacotes[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: const Border(
                left: BorderSide(color: Color(0xFF00897B), width: 6),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _abrirFormulario(pacote: pacote),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _iconeTransporte(pacote.transporte),
                        color: const Color(0xFF00695C),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pacote.destino,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2421),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Transporte: ${pacote.transporte}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFFE082)),
                            ),
                            child: Text(
                              _formatarPreco(pacote.preco),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF8D6E00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Excluir pacote',
                      onPressed: () => _excluirPacote(pacote),
                      icon: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class TelaFormularioPacote extends StatefulWidget {
  final Pacote? pacote;

  const TelaFormularioPacote({super.key, this.pacote});

  @override
  State<TelaFormularioPacote> createState() => _TelaFormularioPacoteState();
}

class _TelaFormularioPacoteState extends State<TelaFormularioPacote> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _destinoController;
  late final TextEditingController _transporteController;
  late final TextEditingController _precoController;
  bool _salvando = false;

  bool get _ehEdicao => widget.pacote != null;

  @override
  void initState() {
    super.initState();
    _destinoController = TextEditingController(text: widget.pacote?.destino ?? '');
    _transporteController = TextEditingController(text: widget.pacote?.transporte ?? '');
    _precoController = TextEditingController(
      text: widget.pacote != null
          ? widget.pacote!.preco.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
  }

  @override
  void dispose() {
    _destinoController.dispose();
    _transporteController.dispose();
    _precoController.dispose();
    super.dispose();
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final destino = _destinoController.text.trim();
    final transporte = _transporteController.text.trim();
    final precoTexto = _precoController.text.trim().replaceAll(',', '.');
    final preco = double.parse(precoTexto);

    final payload = jsonEncode({
      'destino': destino,
      'transporte': transporte,
      'preco': preco,
    });

    setState(() => _salvando = true);

    try {
      final http.Response response;
      if (_ehEdicao) {
        response = await http
            .put(
              Uri.parse('$baseUrl/${widget.pacote!.id}'),
              headers: {'Content-Type': 'application/json'},
              body: payload,
            )
            .timeout(const Duration(seconds: 8));
      } else {
        response = await http
            .post(
              Uri.parse(baseUrl),
              headers: {'Content-Type': 'application/json'},
              body: payload,
            )
            .timeout(const Duration(seconds: 8));
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _ehEdicao
                  ? 'Pacote atualizado com sucesso.'
                  : 'Pacote cadastrado com sucesso.',
            ),
            backgroundColor: const Color(0xFF00695C),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      } else {
        setState(() => _salvando = false);
        _mostrarErro('Erro da API ao salvar (HTTP ${response.statusCode}).');
      }
    } catch (e) {
      setState(() => _salvando = false);
      _mostrarErro('Falha ao conectar com a API em $baseUrl.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_ehEdicao ? 'Editar Pacote' : 'Cadastrar Pacote'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.travel_explore, color: Color(0xFF00695C), size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _ehEdicao
                            ? 'Altere os dados do pacote #${widget.pacote!.id} e confirme.'
                            : 'Preencha os dados para adicionar um novo pacote turístico.',
                        style: const TextStyle(
                          color: Color(0xFF004D40),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _destinoController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Destino',
                  hintText: 'Ex.: Caldas Novas',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o destino do pacote.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _transporteController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Transporte',
                  hintText: 'Ex.: Avião, Ônibus Executivo',
                  prefixIcon: Icon(Icons.directions_transit_outlined),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o meio de transporte.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Preço (R\$)',
                  hintText: 'Ex.: 850,00',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o preço do pacote.';
                  }
                  final numero = double.tryParse(valor.trim().replaceAll(',', '.'));
                  if (numero == null || numero <= 0) {
                    return 'Informe um valor numérico válido maior que zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00695C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _salvando ? null : _salvar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _salvando
                        ? 'Salvando...'
                        : (_ehEdicao ? 'Atualizar Pacote' : 'Salvar Pacote'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}