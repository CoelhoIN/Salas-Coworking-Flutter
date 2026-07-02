import 'package:flutter/material.dart';
import '../models/agendamento.dart';
import '../models/sala.dart';
import '../repositories/agendamento_repository.dart';
import '../repositories/sala_repository.dart';

class AgendamentosPage extends StatefulWidget {
  const AgendamentosPage({super.key});

  @override
  State<AgendamentosPage> createState() => _AgendamentosPageState();
}

class _AgendamentosPageState extends State<AgendamentosPage> {
  final SalaRepository salaRepository = SalaRepository();

  final AgendamentoRepository agendamentoRepository = AgendamentoRepository();

  List<Sala> salas = [];

  List<Agendamento> agendamentos = [];

  @override
  void initState() {
    super.initState();

    carregarDados();
  }

  Future<void> carregarDados() async {
    salas = await salaRepository.listar();

    agendamentos = await agendamentoRepository.listar();

    setState(() {});
  }

  String nomeSala(int id) {
    final sala = salas.firstWhere((sala) => sala.id == id);

    return sala.nome;
  }

  String formatarData(DateTime data) {
    return "${data.day.toString().padLeft(2, '0')}/"
        "${data.month.toString().padLeft(2, '0')}/"
        "${data.year}";
  }

  String formatarHora(DateTime data) {
    return "${data.hour.toString().padLeft(2, '0')}:"
        "${data.minute.toString().padLeft(2, '0')}";
  }

  Future<DateTime?> escolherData() async {
    return await showDatePicker(
      context: context,

      firstDate: DateTime.now(),

      lastDate: DateTime(2030),

      initialDate: DateTime.now(),
    );
  }

  Future<TimeOfDay?> escolherHorario() async {
    return await showTimePicker(context: context, initialTime: TimeOfDay.now());
  }

  void abrirFormularioAgendamento([Agendamento? agendamento]) {
    int? salaSelecionada = agendamento?.salaId;

    DateTime? dataSelecionada;

    TimeOfDay? horaInicio;

    TimeOfDay? horaFim;

    if (agendamento != null) {
      dataSelecionada = agendamento.dataHoraInicio;

      horaInicio = TimeOfDay.fromDateTime(agendamento.dataHoraInicio);

      horaFim = TimeOfDay.fromDateTime(agendamento.dataHoraFim);
    }
    final editando = agendamento != null;

    showDialog(
      context: context,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(editando ? "Editar agendamento" : "Novo agendamento"),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  DropdownButtonFormField<int>(
                    value: salaSelecionada,

                    decoration: const InputDecoration(labelText: "Sala"),

                    items:
                        salas.map((sala) {
                          return DropdownMenuItem(
                            value: sala.id,

                            child: Text(sala.nome),
                          );
                        }).toList(),

                    onChanged: (valor) {
                      setDialogState(() {
                        salaSelecionada = valor;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  ListTile(
                    leading: const Icon(Icons.calendar_month),

                    title: Text(
                      dataSelecionada == null
                          ? "Escolher data"
                          : "${dataSelecionada!.day}/"
                              "${dataSelecionada!.month}/"
                              "${dataSelecionada!.year}",
                    ),

                    onTap: () async {
                      final data = await escolherData();

                      if (data != null) {
                        setDialogState(() {
                          dataSelecionada = data;
                        });
                      }
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.access_time),

                    title: Text(
                      horaInicio == null
                          ? "Horário inicial"
                          : horaInicio!.format(context),
                    ),

                    onTap: () async {
                      final hora = await escolherHorario();

                      if (hora != null) {
                        setDialogState(() {
                          horaInicio = hora;
                        });
                      }
                    },
                  ),

                  ListTile(
                    leading: const Icon(Icons.access_time_filled),

                    title: Text(
                      horaFim == null
                          ? "Horário final"
                          : horaFim!.format(context),
                    ),

                    onTap: () async {
                      final hora = await escolherHorario();

                      if (hora != null) {
                        setDialogState(() {
                          horaFim = hora;
                        });
                      }
                    },
                  ),
                ],
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),

                  child: const Text("Cancelar"),
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (salaSelecionada == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Selecione uma sala.")),
                      );
                      return;
                    }

                    if (dataSelecionada == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Selecione uma data.")),
                      );
                      return;
                    }

                    if (horaInicio == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Selecione o horário de início."),
                        ),
                      );
                      return;
                    }

                    if (horaFim == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Selecione o horário de término."),
                        ),
                      );
                      return;
                    }

                    final inicio = DateTime(
                      dataSelecionada!.year,
                      dataSelecionada!.month,
                      dataSelecionada!.day,
                      horaInicio!.hour,
                      horaInicio!.minute,
                    );

                    final fim = DateTime(
                      dataSelecionada!.year,
                      dataSelecionada!.month,
                      dataSelecionada!.day,
                      horaFim!.hour,
                      horaFim!.minute,
                    );

                    if (!fim.isAfter(inicio)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "O horário de término deve ser maior que o horário de início.",
                          ),
                        ),
                      );
                      return;
                    }

                    final novoAgendamento = Agendamento(
                      id: agendamento?.id,
                      salaId: salaSelecionada!,
                      dataHoraInicio: inicio,
                      dataHoraFim: fim,
                    );

                    try {
                      if (editando) {
                        await agendamentoRepository.atualizar(novoAgendamento);
                      } else {
                        await agendamentoRepository.inserir(novoAgendamento);
                      }

                      Navigator.pop(context);

                      carregarDados();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            editando
                                ? "Agendamento atualizado com sucesso!"
                                : "Agendamento cadastrado com sucesso!",
                          ),
                        ),
                      );
                    } catch (e) {
                      String mensagem = "Erro ao salvar agendamento.";

                      if (e.toString().contains("Já existe um agendamento")) {
                        mensagem =
                            "Já existe um agendamento para essa sala nesse período.";
                      } else if (e.toString().contains(
                        "CHECK constraint failed",
                      )) {
                        mensagem =
                            "O horário de término deve ser maior que o horário de início.";
                      }

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(mensagem)));
                    }
                  },

                  child: Text(editando ? "Salvar alterações" : "Salvar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> excluirAgendamento(Agendamento agendamento) async {
    final confirmar = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Excluir agendamento"),

          content: Text(
            "Deseja excluir o agendamento da ${nomeSala(agendamento.salaId)}?",
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),

              child: const Text("Cancelar"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

              onPressed: () => Navigator.pop(context, true),

              child: const Text("Excluir"),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      try {
        await agendamentoRepository.excluir(agendamento.id!);

        carregarDados();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Agendamento excluído com sucesso!")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Não foi possível excluir o agendamento."),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agendamentos")),

      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormularioAgendamento(),

        child: const Icon(Icons.add),
      ),

      body:
          agendamentos.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(
                      Icons.calendar_month_outlined,

                      size: 70,

                      color: Colors.grey,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Nenhum agendamento",

                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: agendamentos.length,

                itemBuilder: (context, index) {
                  final item = agendamentos[index];

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),

                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),

                            decoration: BoxDecoration(
                              color:
                                  Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,

                              borderRadius: BorderRadius.circular(12),
                            ),

                            child: const Icon(Icons.calendar_month),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(
                                  nomeSala(item.salaId),

                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,

                                    fontSize: 17,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text("📅 ${formatarData(item.dataHoraInicio)}"),

                                Text(
                                  "⏰ ${formatarHora(item.dataHoraInicio)} - ${formatarHora(item.dataHoraFim)}",
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            icon: const Icon(Icons.edit),

                            onPressed: () => abrirFormularioAgendamento(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),

                            onPressed: () => excluirAgendamento(item),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
