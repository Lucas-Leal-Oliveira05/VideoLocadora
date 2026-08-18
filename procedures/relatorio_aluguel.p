DEF VAR c-arquivo        AS CHAR    NO-UNDO.
DEF VAR c-cliente        AS CHAR    NO-UNDO FORMAT "X(40)".
DEF VAR c-filme          AS CHAR    NO-UNDO FORMAT "X(30)".
DEF VAR de-totalaluguel  AS DECIMAL NO-UNDO FORMAT ">>>>>>9.99".

ASSIGN c-arquivo = "c:\videolocadora\export\relatorio_aluguel.txt".

DEF FRAME f-titulo HEADER
    TODAY AT 1 
    "Listagem de Alugueis" AT 25
    STRING(TIME, "hh:mm:ss") TO 79
    WITH WIDTH 80 PAGE-TOP.

DEF FRAME f-cabecalho
    "Aluguel:"     AT 7  aluguel.codAluguel AT 15   NO-LABEL FORMAT ">>>>9"
    "Data:"        AT 55 aluguel.datAluguel   NO-LABEL SKIP
    "Cliente:"     AT 7 c-cliente            NO-LABEL SKIP
    "Endereco:"    AT 6  cliente.codEndereco  NO-LABEL FORMAT "X(50)" SKIP
    "Observacao:"  AT 4  aluguel.observacao   NO-LABEL FORMAT "X(40)" SKIP(1)
    WITH WIDTH 100 NO-BOX STREAM-IO.

DEF FRAME f-itens
    aluguel_filme.codItem       COLUMN-LABEL "Item"       FORMAT ">>>9"
    c-filme                     COLUMN-LABEL "Filme"      FORMAT "X(30)"
    aluguel_filme.numQuantidade COLUMN-LABEL "Quantidade" FORMAT ">>>9"
    filme.valFilme               COLUMN-LABEL "Valor"      FORMAT ">>>>>>9.99"
    aluguel_filme.valTotal       COLUMN-LABEL "Total"      FORMAT ">>>>>>9.99"
    WITH DOWN WIDTH 100 NO-BOX.
    
 DEF FRAME f-footer HEADER
    "Pagina" AT 98 PAGE-NUMBER TO 119
    WITH PAGE-BOTTOM WIDTH 120.

//rel --------------------------------------------------------------------
OUTPUT TO VALUE(c-arquivo) PAGED PAGE-SIZE 35.

VIEW FRAME f-titulo.
VIEW FRAME f-footer.

FOR EACH aluguel NO-LOCK:

    FIND FIRST cliente WHERE cliente.codCliente = aluguel.codCliente NO-LOCK NO-ERROR.

    IF AVAIL cliente THEN
        ASSIGN c-cliente = STRING(cliente.codCliente) + " - " + cliente.nomCliente.
    ELSE
        ASSIGN c-cliente = STRING(aluguel.codCliente) + " - (cliente nao encontrado)".

    DISPLAY
        aluguel.codAluguel
        aluguel.datAluguel
        c-cliente
        cliente.codEndereco WHEN AVAIL cliente
        aluguel.observacao
        WITH FRAME f-cabecalho.

    ASSIGN de-totalaluguel = 0.

    FOR EACH aluguel_filme NO-LOCK
        WHERE aluguel_filme.codAluguel = aluguel.codAluguel
        BY aluguel_filme.codItem:

        FIND FIRST filme WHERE filme.codFilme = aluguel_filme.codFilme NO-LOCK NO-ERROR.

        IF AVAIL filme THEN
            ASSIGN c-filme = STRING(filme.codFilme) + "-" + filme.nomFilme.
        ELSE
            ASSIGN c-filme = STRING(aluguel_filme.codFilme) + "-(filme nao encontrado)".

        DISPLAY
            aluguel_filme.codItem
            c-filme
            aluguel_filme.numQuantidade
            filme.valFilme WHEN AVAIL filme
            aluguel_filme.valTotal
            WITH FRAME f-itens DOWN.

        ASSIGN de-totalaluguel = de-totalaluguel + aluguel_filme.valTotal.
    END.

    PUT "Total Aluguel = " AT 55 de-totalaluguel FORMAT ">>>>>>9.99" SKIP(1).
    PUT UNFORMATTED FILL("=", 89) SKIP(1).

END.

OUTPUT CLOSE.
OS-COMMAND NO-WAIT VALUE("notepad " + c-arquivo).
