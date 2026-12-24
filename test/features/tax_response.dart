import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/cubit/tax_report_cubit.dart';

TaxReportCubit taxResponse() => TaxReportCubit.withReader(
  (year) async => {
    'year': year ?? 2025,
    'exercise': 2026,
    'years': [2025, 2024],
    'version': 'teste',
    'reconciliationTemplate': '{}',
    'notice': 'Revisão necessária',
    'sections': [
      for (final title in ['Renda variável', 'Bens e Direitos', 'Rendimentos'])
        {
          'title': title,
          'empty': 'Sem vendas',
          'rows': title == 'Bens e Direitos'
              ? [
                  {
                    'title': 'CDB A',
                    'detail': 'Conferir informe',
                    'copy': 'Referência enviada pela API',
                  },
                ]
              : [],
          'csv': 'arquivo',
        },
    ],
  },
);
