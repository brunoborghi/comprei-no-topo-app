# CntYearRings

Mostra em que meses de cada ano houve aporte, em anéis ou em lista.

![CntYearRings no tema claro: quatro anos, um ano, seis e oito anos só com os recentes, ano incompleto, lista, e as formas de celular](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-year-rings-claro.png#only-light)
![CntYearRings no tema escuro: quatro anos, um ano, seis e oito anos só com os recentes, ano incompleto, lista, e as formas de celular](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-year-rings-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntyearrings%2Festados)

**Pergunta que responde:** tenho mantido o hábito de aportar?

## Anatomia

1. **Anéis**, um por ano. O mais antigo no centro. Janeiro fica no alto, e os meses seguem o relógio.
2. **Mês com aporte:** arco cheio em `primary`.
3. **Folga:** arco fino e tracejado. O mês não teve aporte, mas não quebrou a sequência.
4. **Mês sem aporte:** arco apagado.
5. **Mês fora do histórico:** não é desenhado.
6. **Centro:** o número da sequência e o nome dela.
7. **Botão "Ver como lista"** ou **"Ver anéis"**.

Cabem quatro anéis. Com mais anos, a legenda diz: "Os 4 anos mais recentes. A lista mostra todos."

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Quatro anos | O máximo de anéis |
| Um ano | Um anel |
| Seis e oito anos | Os quatro recentes, com o aviso |
| Ano corrente incompleto | Os meses que não chegaram ficam sem desenho |
| Lista | Uma linha por ano |
| Lista com oito anos, no celular | Todos os anos |
| Anéis, no celular | A forma menor, quando a pessoa a escolhe |
| Valores ocultos | Nada some: o gráfico não mostra valor |

## Quando usar e quando não usar

Use para:

- a constância dos aportes, na aba Hábitos da Travessia.

Não use para:

- o valor aportado: o gráfico só diz se houve;
- a contagem de um ano num card: use [CntMonthDots](cnt-month-dots.md).

## Conteúdo

- Sem `view`, abre em lista abaixo de 480 px ou com texto a 200%.
- "Folga" não é falha. Não a escreva como erro.

## Acessibilidade

- **Teclado:** o botão de troca recebe foco.
- **Leitor de tela:** cada mês é lido: "Março de 2026: aporte". Os meses fora do histórico não são.
- **Lista:** faz o papel da tabela.
- **Cor:** aporte, folga e falta têm traços diferentes. Em alto contraste, a falta fica mais forte.
- **Movimento reduzido:** os anéis aparecem prontos.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `borderSubtle`, `borderStrong`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `invested`, o tracejado da folga.
- [Medidas](../fundamentos/_gerado/size.md): `progress`.
- [Movimento](../fundamentos/_gerado/motion.md): `deliberate`.

## Código

- Componente: [cnt_year_rings.dart](../../../lib/core/widgets/charts/cnt_year_rings.dart)
- História: [habit_stories.dart](../../../lib/widgetbook/stories/habit_stories.dart)

```dart
CntYearRings(
  years: const [
    CntRingYear(2026, [CntRingMonth.contribution, CntRingMonth.grace]),
  ],
  streak: 14,
  streakLabel: 'meses seguidos',
  view: view,
  onViewChanged: (value) => setState(() => view = value),
)
```

## Relacionados

- [CntMonthStrip](cnt-month-strip.md): os meses de um ano, numa linha.

Conferido em 2027-01-02.
