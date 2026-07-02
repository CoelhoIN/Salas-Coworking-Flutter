import 'package:flutter/material.dart';
import '../models/sala.dart';
import '../repositories/sala_repository.dart';

class SalasPage extends StatefulWidget {
  const SalasPage({super.key});

  @override
  State<SalasPage> createState() => _SalasPageState();
}

class _SalasPageState extends State<SalasPage> {
  final SalaRepository repository = SalaRepository();

  List<Sala> salas = [];

  @override
  void initState() {
    super.initState();

    carregarSalas();
  }

  Future<void> carregarSalas() async {
    salas = await repository.listar();

    setState(() {});
  }

  void abrirFormulario([Sala? sala]) {
    final controller = TextEditingController(text: sala?.nome ?? "");

    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: Text(sala == null ? "Nova sala" : "Editar sala"),

          content: TextField(
            controller: controller,

            decoration: const InputDecoration(labelText: "Nome da sala"),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),

              child: const Text("Cancelar"),
            ),

            ElevatedButton(
              onPressed: () async {
                final nome = controller.text.trim();

                if (nome.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Informe o nome da sala.")),
                  );
                  return;
                }

                try {
                  if (sala == null) {
                    await repository.inserir(Sala(nome: nome));
                  } else {
                    await repository.atualizar(Sala(id: sala.id, nome: nome));
                  }

                  Navigator.pop(context);

                  carregarSalas();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sala == null
                            ? "Sala cadastrada com sucesso!"
                            : "Sala atualizada com sucesso!",
                      ),
                    ),
                  );
                } catch (e) {
                  String mensagem = "Erro ao salvar sala.";

                  if (e.toString().contains("UNIQUE")) {
                    mensagem = "Já existe uma sala com esse nome.";
                  }

                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(mensagem)));
                }
              },

              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }

  Future<void> excluirSala(Sala sala) async {
    final confirmar = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text("Excluir sala"),

          content: Text("Deseja realmente excluir a sala \"${sala.nome}\"?"),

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
        await repository.excluir(sala.id!);

        carregarSalas();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sala excluída com sucesso!")),
        );
      } catch (e) {
        String mensagem = "Não foi possível excluir essa sala.";

        if (e.toString().contains("agendamento futuro")) {
          mensagem =
              "Não é possível excluir uma sala com agendamentos futuros.";
        } else if (e.toString().contains("FOREIGN KEY")) {
          mensagem =
              "Não é possível excluir uma sala que possui agendamentos cadastrados.";
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(mensagem)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Salas")),

      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),

        child: const Icon(Icons.add),
      ),

      body:
          salas.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(
                      Icons.meeting_room_outlined,

                      size: 70,

                      color: Colors.grey,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Nenhuma sala cadastrada",

                      style: TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(16),

                itemCount: salas.length,

                itemBuilder: (context, index) {
                  final sala = salas[index];

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: const Icon(Icons.meeting_room),
                      ),

                      title: Text(
                        sala.nome,

                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),

                            onPressed: () => abrirFormulario(sala),
                          ),

                          IconButton(
                            icon: const Icon(Icons.delete),

                            onPressed: () => excluirSala(sala),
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
