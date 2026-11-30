import 'package:flutter/material.dart';

import '../app_cores.dart';
import 'tela_agenda.dart';
import 'tela_lembretes.dart';
import 'tela_pendentes.dart';

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int aba = 0;

  void irParaLembretes() {
    setState(() => aba = 2);
  }

  @override
  Widget build(BuildContext context) {
    final telas = [
      TelaAgenda(aoAbrirLembretes: irParaLembretes),
      const TelaPendentes(),
      const TelaLembretes(),
    ];

    return Scaffold(
      body: telas[aba],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppCores.borda)),
        ),
        child: BottomNavigationBar(
          currentIndex: aba,
          onTap: (indice) => setState(() => aba = indice),
          backgroundColor: AppCores.fundo,
          selectedItemColor: AppCores.destaque,
          unselectedItemColor: AppCores.textoSuave,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Agenda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.checklist_outlined),
              activeIcon: Icon(Icons.checklist),
              label: 'Pendentes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_none),
              activeIcon: Icon(Icons.notifications),
              label: 'Lembretes',
            ),
          ],
        ),
      ),
    );
  }
}
