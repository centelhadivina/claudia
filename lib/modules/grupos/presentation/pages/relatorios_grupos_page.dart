import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/tipo_grupo.dart';
import '../../../../core/utils/excel_exporter.dart';
import '../../domain/entities/gestao_grupo_membro.dart';
import '../controllers/gestao_grupo_controller.dart';

class RelatoriosGruposPage extends StatefulWidget {
  final TipoGrupo tipo;
  const RelatoriosGruposPage(this.tipo, {super.key});

  @override
  State<RelatoriosGruposPage> createState() => _RelatoriosGruposPageState();
}

class _RelatoriosGruposPageState extends State<RelatoriosGruposPage> {
  late final controller = Get.find<GestaoGrupoController>(
    tag: widget.tipo.codigo,
  );

  String? atividadeEspiritualFiltro;
  String? nomeGrupoFiltro;
  String? funcaoFiltro;

  late Future<void> carga = controller.carregarTodos();
  List<GestaoGrupoMembro> resultados = [];
  bool relatorioGerado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Relatórios · ${widget.tipo.titulo}'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder<void>(
        future: carga,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => carga = controller.carregarTodos()),
                child: const Text('Falha ao carregar. Tentar novamente'),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return _painel();
        },
      ),
    );
  }

  Widget _painel() => LayoutBuilder(
    builder: (context, limites) {
      if (limites.maxWidth < 720) {
        if (!relatorioGerado) return _filtros();
        return Column(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => relatorioGerado = false),
              icon: const Icon(Icons.filter_list),
              label: const Text('Editar filtros'),
            ),
            Expanded(child: _resultados()),
          ],
        );
      }
      return Row(
        children: [
          SizedBox(width: 350, child: _filtros()),
          Expanded(child: _resultados()),
        ],
      );
    },
  );

  Widget _filtros() => Container(
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      border: Border(right: BorderSide(color: Colors.grey.shade300)),
    ),
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'FILTROS',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Divider(),

        if (widget.tipo.temAtividade)
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: atividadeEspiritualFiltro,
            decoration: const InputDecoration(
              labelText: 'Atividade Espiritual',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('(Todas)'),
              ),
              ...controller.atividades.map((atividade) {
                return DropdownMenuItem<String>(
                  value: atividade,
                  child: Text(atividade),
                );
              }),
            ],
            onChanged: (v) {
              setState(() {
                atividadeEspiritualFiltro = v;
              });
            },
          ),

        const SizedBox(height: 16),

        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: nomeGrupoFiltro,
          decoration: InputDecoration(
            labelText: 'Grupo',
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
          items: [
            const DropdownMenuItem<String>(value: null, child: Text('(Todos)')),
            ...controller.grupos.map((g) => g.nome).map((grupo) {
              return DropdownMenuItem<String>(value: grupo, child: Text(grupo));
            }),
          ],
          onChanged: (v) => setState(() => nomeGrupoFiltro = v),
        ),

        const SizedBox(height: 16),

        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: funcaoFiltro,
          decoration: const InputDecoration(
            labelText: 'Função',
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
          items: [
            const DropdownMenuItem<String>(value: null, child: Text('(Todas)')),
            ...widget.tipo.funcoes.map((funcao) {
              return DropdownMenuItem<String>(
                value: funcao,
                child: Text(funcao),
              );
            }),
          ],
          onChanged: (v) => setState(() => funcaoFiltro = v),
        ),

        const SizedBox(height: 24),

        ElevatedButton.icon(
          onPressed: _gerarRelatorio,
          icon: const Icon(Icons.analytics),
          label: const Text('Gerar Relatório'),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.deepPurple,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),

        const SizedBox(height: 8),

        OutlinedButton.icon(
          onPressed: _limparFiltros,
          icon: const Icon(Icons.clear_all),
          label: const Text('Limpar Filtros'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    ),
  );

  Widget _resultados() => Column(
    children: [
      // Cabeçalho com total e botão exportar
      if (relatorioGerado)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade50,
            border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
          ),
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.assessment, color: Colors.deepPurple.shade700),

              Text(
                'Registros: ${resultados.length}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple.shade700,
                ),
              ),

              if (resultados.isNotEmpty)
                ElevatedButton.icon(
                  onPressed: _exportarParaExcel,
                  icon: const Icon(Icons.file_download),
                  label: const Text('Exportar para Excel'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.deepPurple.shade700,
                  ),
                ),
            ],
          ),
        ),

      // Tabela de resultados
      Expanded(
        child: relatorioGerado
            ? resultados.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Nenhum registro encontrado',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tente ajustar os filtros',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text('Nº Cadastro')),
                            DataColumn(label: Text('Nome')),
                            DataColumn(label: Text('Status')),
                            if (widget.tipo.temAtividade)
                              DataColumn(label: Text('Atividade')),
                            DataColumn(label: Text('Grupo')),
                            DataColumn(label: Text('Função')),
                            DataColumn(label: Text('Última Alteração')),
                          ],
                          rows: resultados.map((membro) {
                            return DataRow(
                              cells: [
                                DataCell(Text(membro.numeroCadastro)),
                                DataCell(Text(membro.nome)),
                                DataCell(
                                  Chip(
                                    label: Text(
                                      membro.status,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor:
                                        membro.status.toUpperCase() ==
                                            'MEMBRO ATIVO'
                                        ? Colors.green.shade100
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                if (widget.tipo.temAtividade)
                                  DataCell(
                                    SizedBox(
                                      width: 150,
                                      child: Text(
                                        membro.atividadeEspiritual,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                DataCell(
                                  SizedBox(
                                    width: 180,
                                    child: Text(
                                      membro.nomeGrupo,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Chip(
                                    label: Text(
                                      membro.funcao,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor: membro.funcao == 'Líder'
                                        ? Colors.orange.shade100
                                        : Colors.blue.shade100,
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    _formatarData(membro.dataUltimaAlteracao),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selecione os filtros e clique em "Gerar Relatório"',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    ],
  );

  Future<void> _exportarParaExcel() async {
    try {
      final salvo = await exportarParaExcel(
        nomeArquivo: widget.tipo.arquivo,
        nomePlanilha: widget.tipo.planilha,
        cabecalhos: [
          'Nº Cadastro',
          'Nome',
          'Status',
          if (widget.tipo.temAtividade) 'Atividade',
          'Grupo',
          'Função',
          'Última Alteração',
        ],
        linhas: resultados
            .map(
              (membro) => [
                membro.numeroCadastro,
                membro.nome,
                membro.status,
                if (widget.tipo.temAtividade) membro.atividadeEspiritual,
                membro.nomeGrupo,
                membro.funcao,
                _formatarData(membro.dataUltimaAlteracao),
              ],
            )
            .toList(),
      );
      if (salvo) {
        Get.snackbar('Sucesso', 'Relatório exportado com sucesso!');
      }
    } catch (error) {
      Get.snackbar('Erro', 'Não foi possível exportar o relatório: $error');
    }
  }

  String _formatarData(DateTime? data) {
    if (data == null) return '-';
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  void _gerarRelatorio() {
    setState(() {
      resultados = controller.filtrar(
        atividadeEspiritual: atividadeEspiritualFiltro,
        nomeGrupo: nomeGrupoFiltro,
        funcao: funcaoFiltro,
      );
      relatorioGerado = true;
    });
  }

  void _limparFiltros() {
    setState(() {
      atividadeEspiritualFiltro = null;
      nomeGrupoFiltro = null;
      funcaoFiltro = null;

      resultados = [];
      relatorioGerado = false;
    });
  }
}
