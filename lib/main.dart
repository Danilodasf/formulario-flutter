import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Formulário de Cadastro')),
        body: const Formulario(),
      ),
    );
  }
}

class Formulario extends StatefulWidget {
  const Formulario({super.key});

  @override
  _FormularioState createState() => _FormularioState();
}

class _FormularioState extends State<Formulario> {
  final _formKey = GlobalKey<FormState>();
  String? _nomeCompleto;
  DateTime? _dataNascimento;
  String? _sexo;
  final List<String> _opcoesSexo = ['Homem', 'Mulher'];

  // Função para verificar se é maior de 18 anos
  bool isMaiorDe18(DateTime dataNascimento) {
    final hoje = DateTime.now();
    final idade = hoje.year - dataNascimento.year;
    final mes = hoje.month - dataNascimento.month;
    final dia = hoje.day - dataNascimento.day;

    if (mes < 0 || (mes == 0 && dia < 0)) {
      return idade - 1 >= 18;
    }
    return idade >= 18;
  }

  // Função para selecionar data
  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dataNascimento) {
      setState(() {
        _dataNascimento = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Campo Nome Completo
            TextFormField(
              decoration: const InputDecoration(labelText: 'Nome Completo'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, insira seu nome completo';
                }
                return null;
              },
              onSaved: (value) {
                _nomeCompleto = value;
              },
            ),
            const SizedBox(height: 16),

            // Campo Data de Nascimento
            TextFormField(
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Data de Nascimento',
                hintText: _dataNascimento == null
                    ? 'Selecione a data'
                    : '${_dataNascimento!.day}/${_dataNascimento!.month}/${_dataNascimento!.year}',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selecionarData(context),
                ),
              ),
              validator: (value) {
                if (_dataNascimento == null) {
                  return 'Por favor, selecione sua data de nascimento';
                }
                if (!isMaiorDe18(_dataNascimento!)) {
                  return 'É necessário ter mais de 18 anos';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Campo Sexo
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Sexo'),
              items: _opcoesSexo.map((String sexo) {
                return DropdownMenuItem<String>(
                  value: sexo,
                  child: Text(sexo),
                );
              }).toList(),
              validator: (value) {
                if (value == null) {
                  return 'Por favor, selecione seu sexo';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {
                  _sexo = value;
                });
              },
              onSaved: (value) {
                _sexo = value;
              },
            ),
            const SizedBox(height: 20),

            // Botão de Enviar
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Cadastro realizado!\nNome: $_nomeCompleto\nData: ${_dataNascimento!.day}/${_dataNascimento!.month}/${_dataNascimento!.year}\nSexo: $_sexo',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Cadastrar'),
            ),
          ],
        ),
      ),
    );
  }
}