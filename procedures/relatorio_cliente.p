DEF VAR c-arquivo AS CHAR NO-UNDO.
DEFINE VARIABLE c-cidade AS CHARACTER   NO-UNDO FORMAT "X(30)".

ASSIGN c-arquivo = "c:\videolocadora\export\relatorio_cliente.txt".

DEF FRAME f-relatorio
    cliente.codCliente  COLUMN-LABEL "Codigo"     FORMAT ">>>>9"
    cliente.nomCliente  COLUMN-LABEL "Nome"       FORMAT "X(15)"
    cliente.codEndereco COLUMN-LABEL "Endereco"   FORMAT "X(25)"
    c-cidade            COLUMN-LABEL "Cidade"     FORMAT "X(30)"
    cliente.observacao  COLUMN-LABEL "Observacao" FORMAT "X(20)"
    WITH DOWN WIDTH 120 NO-BOX.
    
DEF FRAME f-header HEADER
    TODAY AT 1 
    "Relatorio de Clientes" AT 25
    STRING(TIME, "hh:mm:ss") TO 79
    WITH WIDTH 80 CENTERED PAGE-TOP.
    
DEF FRAME f-footer HEADER
    "Pagina" AT 98 PAGE-NUMBER TO 119
    WITH PAGE-BOTTOM WIDTH 120.
    
    
//rel --------------------------------------------------------------------
OUTPUT TO VALUE(c-arquivo) PAGED PAGE-SIZE 15.
 
VIEW FRAME f-header.
VIEW FRAME f-footer.

FOR EACH cliente NO-LOCK:
    FIND FIRST cidade
        WHERE cidade.codCidade = cliente.codCidade NO-LOCK NO-ERROR.
    IF AVAIL cidade THEN
        ASSIGN c-cidade = STRING(cliente.codCidade) + " - " + cidade.nomcidade.
    ELSE
        ASSIGN c-cidade = STRING(cliente.codCidade) + " - (cidade nao encontrada)".
    DISPLAY
        cliente.codCliente
        cliente.nomCliente
        cliente.codEndereco
        c-cidade
        cliente.observacao
        WITH FRAME f-relatorio DOWN.
END.

OUTPUT CLOSE.
OS-COMMAND NO-WAIT VALUE("notepad " + c-arquivo).
