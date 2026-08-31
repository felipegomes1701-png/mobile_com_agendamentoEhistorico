import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// --- TELA DE SELECIONAR DATA E HORA ---
class SelecionarDataHoraScreen extends StatefulWidget {
  final Map<String, dynamic> servicoSelecionado;
  final Map<String, dynamic> funcionarioSelecionado;
  final int idCliente; // <--- Recebe o ID do cliente logado

  const SelecionarDataHoraScreen({
    super.key,
    required this.servicoSelecionado,
    required this.funcionarioSelecionado,
    required this.idCliente, // <--- Obrigatório no construtor
  });

  @override
  _SelecionarDataHoraScreenState createState() => _SelecionarDataHoraScreenState();
}

class _SelecionarDataHoraScreenState extends State<SelecionarDataHoraScreen> {
  DateTime? _dataSelecionada;
  String? _horarioSelecionado;
  bool _carregando = false;

  final List<String> _horarios = [
    '09:00', '10:00', '11:00', '13:00', '14:00', '15:00', '16:00', '17:00', '18:00'
  ];

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _dataSelecionada) {
      setState(() {
        _dataSelecionada = picked;
      });
    }
  }

  Future<void> _finalizarAgendamento() async {
    if (_dataSelecionada == null || _horarioSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data e o horário do agendamento!')),
      );
      return;
    }

    setState(() {
      _carregando = true;
    });

    try {
      String dataFormatada = "${_dataSelecionada!.year.toString().padLeft(4, '0')}-"
                            "${_dataSelecionada!.month.toString().padLeft(2, '0')}-"
                            "${_dataSelecionada!.day.toString().padLeft(2, '0')}";

      final response = await http.post(
        Uri.parse('http://localhost/TCC/projeto_web/api/salvar_agendamento.php'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "id_cliente": widget.idCliente, // <--- Usa o ID real recebido via widget
          "id_servico": widget.servicoSelecionado['id_servico'],
          "id_funcionario": widget.funcionarioSelecionado['id_funcionario'],
          "data_agendamento": dataFormatada,
          "horario": _horarioSelecionado,
        }),
      );

      final data = json.decode(response.body);

      setState(() {
        _carregando = false;
      });

      if (data['status'] == 'sucesso') {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Sucesso!'),
            content: const Text('Agendamento realizado com sucesso.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); 
                  Navigator.pop(context); 
                  Navigator.pop(context); 
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro: ${data['mensagem']}')),
        );
      }
    } catch (e) {
      setState(() {
        _carregando = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro de conexão ao salvar agendamento: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha Data e Horário')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumo:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('Serviço: ${widget.servicoSelecionado['descricao']}'),
                    Text('Profissional: ${widget.funcionarioSelecionado['nome']}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _selecionarData(context),
              icon: const Icon(Icons.calendar_today),
              label: Text(_dataSelecionada == null
                  ? 'Selecionar Data'
                  : 'Data: ${_dataSelecionada!.day}/${_dataSelecionada!.month}/${_dataSelecionada!.year}'),
            ),
            const SizedBox(height: 20),
            const Text('Selecione o Horário:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _horarios.length,
                itemBuilder: (context, index) {
                  final hora = _horarios[index];
                  final selecionado = _horarioSelecionado == hora;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(hora),
                      selected: selecionado,
                      onSelected: (bool selected) {
                        setState(() {
                          _horarioSelecionado = hora;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            _carregando
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: _finalizarAgendamento,
                    child: const Text('Confirmar Agendamento', style: TextStyle(fontSize: 16)),
                  ),
          ],
        ),
      ),
    );
  }
}

// --- TELA DE SELECIONAR PROFISSIONAL ---
class SelecionarProfissionalScreen extends StatefulWidget {
  final Map<String, dynamic> servicoSelecionado;
  final int idCliente; // <--- Recebe o ID do cliente logado

  const SelecionarProfissionalScreen({
    super.key, 
    required this.servicoSelecionado,
    required this.idCliente, // <--- Obrigatório no construtor
  });

  @override
  _SelecionarProfissionalScreenState createState() => _SelecionarProfissionalScreenState();
}

class _SelecionarProfissionalScreenState extends State<SelecionarProfissionalScreen> {
  List<dynamic> funcionarios = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _buscarFuncionarios();
  }

  Future<void> _buscarFuncionarios() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/TCC/projeto_web/api/get_funcionarios.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'sucesso') {
          setState(() {
            funcionarios = data['dados'];
            carregando = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        carregando = false;
      });
      print("Erro ao carregar funcionários: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha o Profissional')),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : funcionarios.isEmpty
              ? const Center(child: Text('Nenhum profissional cadastrado.'))
              : ListView.builder(
                  itemCount: funcionarios.length,
                  itemBuilder: (context, index) {
                    final func = funcionarios[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(func['nome'][0].toUpperCase()),
                        ),
                        title: Text(func['nome']),
                        subtitle: Text('Tel: ${func['telefone']}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Avança repassando o serviço, o funcionário e o idCliente adiante
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SelecionarDataHoraScreen(
                                servicoSelecionado: widget.servicoSelecionado,
                                funcionarioSelecionado: func,
                                idCliente: widget.idCliente, // <--- Repassa o ID para a última tela
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}