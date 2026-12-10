"""Writes plano-de-ensino-exemplo.pdf, a made-up syllabus to try the app with.

It follows the layout the app reads (see SyllabusParser): the discipline's name
under its label, an assessments table and a class schedule, each row a line
with its cells far apart. No real course, professor or institution is in it.

Uses only the standard library. Run from anywhere:

    python exemplos/gerar_plano_exemplo.py

test/domain/syllabus/syllabus_parser_test.dart has the same rows: change both.
"""

from pathlib import Path

TITLE = 'PLANO DE ENSINO FICTÍCIO'
NOTICE = [
    'Documento de exemplo para testar o SemestreFácil. Não é um plano de ensino real:',
    'a disciplina, o código, as datas e a turma foram inventados.',
]

# (label row, value row), with the cell of the second column at x = 400.
HEADER = [
    ('Nome do Componente Curricular em português:', 'Código:'),
    ('Programação Funcional', 'EXE101'),
    ('Nome do Componente Curricular em inglês:', 'Turma:'),
    ('Functional Programming', 'T01'),
    ('Período letivo:', 'Carga horária:'),
    ('2027/1', '60 horas'),
]

ASSESSMENTS_COLUMNS = (50, 230, 290, 400)
ASSESSMENTS = [
    ('Descrição da avaliação', 'Peso (%)', 'Data', 'Conteúdo avaliado'),
    ('Lista de exercícios 1', '10', '26/03/2027', 'Aulas 1 a 6'),
    ('Prova 1', '25', '09/04/2027', 'Aulas 1 a 10'),
    ('Trabalho prático', '25', '14/05/2027', 'Aulas 1 a 18'),
    # The schedule below says 16/06: the app keeps the schedule's date and
    # shows this one as a warning on the review screen.
    ('Prova 2', '30', '18/06/2027', 'Aulas 11 a 28'),
    ('Participação', '10', 'Ao longo do semestre', 'Todas as aulas'),
    ('Exame Especial', '100', '09/07/2027', 'Todo o conteúdo'),
]

SCHEDULE_COLUMNS = (50, 100, 190)
SCHEDULE = [
    ('Aula', 'Data', 'Conteúdo previsto'),
    ('1', '08/03/2027', 'Apresentação do plano de ensino'),
    ('2', '10/03/2027', 'Funções puras e imutabilidade'),
    ('5', '19/03/2027', 'Funções de ordem superior: map, filter e reduce'),
    ('7', '26/03/2027', 'Recursão sobre sequências'),
    ('10', '09/04/2027', 'Prova 1'),
    ('12', '16/04/2027', 'Tipos algébricos e casamento de padrões'),
    ('15', '28/04/2027', 'Avaliação preguiçosa'),
    # Only in the schedule: the app finds it here.
    ('17', '07/05/2027', 'Lista de exercícios 2'),
    ('19', '14/05/2027', 'Trabalho prático'),
    ('22', '26/05/2027', 'Mônadas e efeitos'),
    ('25', '07/06/2027', 'Concorrência funcional'),
    ('28', '16/06/2027', 'Prova 2'),
    ('29', '23/06/2027', 'Revisão para o exame especial'),
    ('30', '09/07/2027', 'Exame especial'),
]

FOOTER = 'Observação: datas sujeitas a mudança no decorrer do semestre.'

PAGE_WIDTH, PAGE_HEIGHT = 595, 842  # A4, in points
ROW = 17


def pdf_text(text):
    """A PDF literal string in WinAnsi, the encoding of the standard fonts."""
    raw = text.encode('cp1252')
    for char in (b'\\', b'(', b')'):
        raw = raw.replace(char, b'\\' + char)
    return b'(' + raw + b')'


class Page:
    def __init__(self):
        self.ops = []

    def text(self, x, y, text, size=10, bold=False):
        font = b'/F2' if bold else b'/F1'
        self.ops.append(
            b'BT %s %d Tf 1 0 0 1 %d %d Tm %s Tj ET'
            % (font, size, x, y, pdf_text(text))
        )

    def line(self, y, x1=50, x2=PAGE_WIDTH - 50, gray=0.75):
        self.ops.append(
            b'%.2f G 0.6 w %d %d m %d %d l S' % (gray, x1, y, x2, y)
        )

    def table(self, y, columns, rows):
        """Draws the rows from y down, the first one bold. Returns the next y."""
        for index, cells in enumerate(rows):
            for x, cell in zip(columns, cells):
                self.text(x, y, cell, bold=index == 0)
            if index == 0:
                self.line(y - 5, gray=0.4)
            y -= ROW
        self.line(y + ROW - 5)
        return y

    def content(self):
        return b'\n'.join(self.ops)


def build_page():
    page = Page()
    y = PAGE_HEIGHT - 70
    page.text(50, y, TITLE, size=15, bold=True)
    y -= 22
    for line in NOTICE:
        page.text(50, y, line, size=9)
        y -= 13
    y -= 14

    for index, (left, right) in enumerate(HEADER):
        is_label = index % 2 == 0
        page.text(50, y, left, bold=is_label)
        page.text(400, y, right, bold=is_label)
        y -= ROW if is_label else ROW + 6

    y -= 12
    page.text(50, y, 'Atividades Avaliativas', size=12, bold=True)
    y = page.table(y - 22, ASSESSMENTS_COLUMNS, ASSESSMENTS)

    y -= 22
    page.text(50, y, 'Cronograma', size=12, bold=True)
    y = page.table(y - 22, SCHEDULE_COLUMNS, SCHEDULE)

    page.text(50, y - 12, FOOTER, size=9)
    return page


def write_pdf(path, page):
    content = page.content()
    objects = [
        b'<< /Type /Catalog /Pages 2 0 R >>',
        b'<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
        b'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %d %d] '
        b'/Resources << /Font << /F1 5 0 R /F2 6 0 R >> >> /Contents 4 0 R >>'
        % (PAGE_WIDTH, PAGE_HEIGHT),
        b'<< /Length %d >>\nstream\n%s\nendstream' % (len(content), content),
        b'<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
        b'/Encoding /WinAnsiEncoding >>',
        b'<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold '
        b'/Encoding /WinAnsiEncoding >>',
        b'<< /Title %s /Producer (SemestreFacil exemplos/gerar_plano_exemplo.py) >>'
        % pdf_text(TITLE.capitalize()),
    ]

    out = bytearray(b'%PDF-1.4\n%\xe2\xe3\xcf\xd3\n')
    offsets = []
    for number, body in enumerate(objects, start=1):
        offsets.append(len(out))
        out += b'%d 0 obj\n%s\nendobj\n' % (number, body)
    xref = len(out)
    out += b'xref\n0 %d\n0000000000 65535 f \n' % (len(objects) + 1)
    for offset in offsets:
        out += b'%010d 00000 n \n' % offset
    out += (
        b'trailer\n<< /Size %d /Root 1 0 R /Info %d 0 R >>\nstartxref\n%d\n%%%%EOF\n'
        % (len(objects) + 1, len(objects), xref)
    )
    path.write_bytes(bytes(out))


if __name__ == '__main__':
    target = Path(__file__).with_name('plano-de-ensino-exemplo.pdf')
    write_pdf(target, build_page())
    print(f'Escrito: {target}')
