import 'package:flutter/material.dart';
import 'salas_page.dart';
import 'agendamentos_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget menuCard({
    required BuildContext context,

    required IconData icon,

    required String title,

    required String subtitle,

    required Widget page,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),

      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },

      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,

                  borderRadius: BorderRadius.circular(15),
                ),

                child: Icon(icon, size: 35),
              ),

              const SizedBox(width: 20),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      fontSize: 20,

                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(subtitle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Salas Coworking")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              "Bem-vindo(a)!",

              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const Text(
              "Gerencie seus espaços e horários",

              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            menuCard(
              context: context,

              icon: Icons.meeting_room,

              title: "Salas",

              subtitle: "Cadastre e gerencie salas",

              page: const SalasPage(),
            ),

            const SizedBox(height: 20),

            menuCard(
              context: context,

              icon: Icons.calendar_month,

              title: "Agendamentos",

              subtitle: "Controle reservas",

              page: const AgendamentosPage(),
            ),
          ],
        ),
      ),
    );
  }
}
