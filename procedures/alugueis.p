USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

{c:/videolocadora/includes/buttons.i}

DEF BUTTON bt-addbr LABEL "Adicionar" SIZE 15 BY 1.
DEF BUTTON bt-updbr LABEL "Modificar" SIZE 15 BY 1.
DEF BUTTON bt-delbr LABEL "Eliminar"  SIZE 15 BY 1.
DEF BUTTON bt-savealuguel LABEL "Salvar" SIZE 15 BY 1.
DEF BUTTON bt-cancaluguel LABEL "Cancelar" SIZE 15 BY 1.

DEFINE BUFFER b-browse FOR aluguel.

DEF VAR r-row AS ROWID NO-UNDO.
DEF VAR c-opcaoaluguel AS CHAR NO-UNDO.
DEF VAR c-NomeFilme AS CHAR FORMAT "X(60)" NO-UNDO.

DEF QUERY qr-alugados FOR
    b-browse,
    aluguel_filme,
    filme
    SCROLLING.

DEF BROWSE br-alugados QUERY qr-alugados DISPLAY
    aluguel_filme.codItem       COLUMN-LABEL "Item"
    aluguel_filme.codFilme      COLUMN-LABEL "Filme"
    filme.nomfilme                 COLUMN-LABEL "Filme"
    aluguel_filme.numquantidade COLUMN-LABEL "Quantidade"
    filme.valFilme                COLUMN-LABEL "Valor"
    aluguel_filme.valTotal       COLUMN-LABEL "Total"
    WITH SEPARATORS 10 DOWN TITLE "Filmes alugados".

DEF FRAME f-dados
    bt-first AT ROW 1.5 COL 2 bt-prev bt-next bt-last bt-add bt-upd 
        bt-del bt-save bt-canc bt-export 
    bt-sair SKIP
    aluguel.codaluguel  AT 20 aluguel.datAluguel SKIP
    aluguel.codcliente  LABEL "Cliente" AT 20 cliente.nomcliente SKIP
    cliente.codendereco AT 20
    aluguel.observacao  AT 20 SKIP(1)
    br-alugados AT 5 SKIP
    bt-addbr AT 5 bt-updbr bt-delbr
    WITH SIDE-LABELS THREE-D WIDTH 140 VIEW-AS DIALOG-BOX TITLE "Manutencao de alugueis".

DEF FRAME f-alugueis
    aluguel_filme.codFilme COLON 12  c-nomefilme NO-LABEL AT 25 SKIP
    aluguel_filme.numQuantidade COLON 12  SKIP
    aluguel_filme.valTotal      COLON 12 SKIP
    bt-savealuguel bt-cancaluguel
    WITH SIDE-LABELS THREE-D WIDTH 100 VIEW-AS DIALOG-BOX TITLE "Filmes a alugar".
    
    
ON 'leave':U OF aluguel_filme.codfilme IN FRAME f-alugueis DO:
    DEFINE VARIABLE i-Cod AS INTEGER NO-UNDO.    
    i-Cod = INTEGER(SELF:SCREEN-VALUE) NO-ERROR.

    FIND FIRST filme
        WHERE filme.codFilme = i-Cod NO-LOCK NO-ERROR.

    IF AVAILABLE filme THEN DO:
        ASSIGN c-NomeFilme = filme.nomFilme.

        DISPLAY c-NomeFilme WITH FRAME f-alugueis.
    END.
    ELSE DO:
        DISPLAY "" @ c-nomefilme WITH FRAME f-alugueis.
    END.
END.

ON LEAVE OF aluguel_filme.numQuantidade IN FRAME f-alugueis DO:
    DEFINE VARIABLE i-Qtd AS INTEGER NO-UNDO.
    i-Qtd = INTEGER(SELF:SCREEN-VALUE) NO-ERROR.
    IF AVAILABLE filme THEN DO:
        DISPLAY
            filme.valFilme * i-Qtd @ aluguel_filme.valTotal
                WITH FRAME f-alugueis.
    END.
END.



{c:/videolocadora/includes/crud.i &tabela = aluguel
                                  &codigo = codaluguel
                                  &seq = codaluguel
                                  &botoesbr = yes
                                  &tabeladel = aluguel_filme
                                  &codigodel = codaluguel}

ON 'choose':U OF bt-addbr DO:
    ASSIGN c-opcaoaluguel = "add".
    RUN pi-habilitaaluguel.        
END.

ON 'choose':U OF bt-savealuguel DO:
    CASE c-opcaoaluguel:
        WHEN "add" THEN DO:
            RUN pi-createaluguel.    
        END.
        
        WHEN "upd" THEN DO:
            RUN pi-updatealuguel.    
        END.
    END CASE.
    PAUSE 0.
    APPLY "ENDKEY" TO FRAME f-alugueis.

END.

ON 'choose':U OF bt-updbr DO:
    ASSIGN c-opcaoaluguel = "upd".
    RUN pi-habilitaaluguel.
END.

ON 'value-changed':U OF br-alugados DO:
    ASSIGN r-row = ROWID(aluguel_filme).
END.

ON 'choose':U OF bt-delbr DO:
    RUN pi-deletealuguel.
END.

ON CHOOSE OF bt-cancaluguel DO:
    APPLY "ENDKEY" TO FRAME f-alugueis.
END.

ON "ESC":U OF FRAME f-alugueis DO:
    RETURN NO-APPLY.
END.

ASSIGN l-telaaluguel = YES.
RUN pi-habilita ("").
WAIT-FOR ENDKEY OF FRAME f-dados.

PROCEDURE pi-display:
    DEFINE VARIABLE iCod AS INTEGER NO-UNDO.

    ASSIGN iCod = aluguel.codAluguel.

    OPEN QUERY qr-alugados FOR
        EACH b-browse
            WHERE b-browse.codAluguel = iCod NO-LOCK,
        EACH aluguel_filme
            WHERE aluguel_filme.codAluguel = b-browse.codAluguel NO-LOCK,
        FIRST filme
            WHERE filme.codFilme = aluguel_filme.codFilme NO-LOCK.

    GET FIRST qr-alugados NO-LOCK.

    IF AVAILABLE aluguel_filme THEN
        r-row = ROWID(aluguel_filme).
    ELSE DO:
        r-row = ?.
    END.
    FIND FIRST cliente WHERE cliente.codcliente = aluguel.codcliente NO-LOCK NO-ERROR.

    IF AVAIL cliente THEN DO:
        DISP aluguel.codaluguel 
             aluguel.dataluguel 
             aluguel.codcliente   
             cliente.nomcliente 
             cliente.codendereco 
             aluguel.observacao WITH FRAME f-dados.
    END.
    ELSE DO:
        DISP aluguel.codaluguel 
             aluguel.dataluguel 
             aluguel.codcliente   
             aluguel.observacao WITH FRAME f-dados.
        DISP "" @ cliente.nomcliente
             "" @ cliente.codendereco WITH FRAME f-dados.
    END.
END PROCEDURE.

PROCEDURE pi-habilita-campos:
    ENABLE aluguel.dataluguel
           aluguel.codcliente
           aluguel.observacao WITH FRAME f-dados.
END PROCEDURE.

PROCEDURE pi-valida-assign:
    DEFINE VARIABLE iCliente AS INTEGER NO-UNDO.

    iCliente = INTEGER(aluguel.codcliente:SCREEN-VALUE IN FRAME f-dados) NO-ERROR.

    IF CAN-FIND(FIRST cliente WHERE cliente.codcliente = iCliente) THEN DO:
        RETURN "ok".
    END.
    ELSE DO:
        MESSAGE "Cliente nao encontrado" VIEW-AS ALERT-BOX ERROR.
        RETURN "erro".
    END.
END PROCEDURE.

PROCEDURE pi-valida-delete:
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-create:
    CREATE aluguel.
    ASSIGN aluguel.codaluguel = i-codigo.
    DO WITH FRAME f-dados:
    ASSIGN
        aluguel.datAluguel
        aluguel.codcliente
        aluguel.observacao.
    END.
END PROCEDURE.

PROCEDURE pi-createaluguel:
    DEFINE VARIABLE iProximoItem AS INTEGER NO-UNDO.
    DEFINE VARIABLE iCodFilme   AS INTEGER NO-UNDO.
    iCodFilme = INTEGER(aluguel_filme.codFilme:SCREEN-VALUE IN FRAME f-alugueis) NO-ERROR.
    IF NOT CAN-FIND(FIRST filme WHERE filme.codFilme = iCodFilme) THEN DO:
        MESSAGE "Filme nao encontrado" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.
    iProximoItem = 0.
    FOR EACH aluguel_filme NO-LOCK
        WHERE aluguel_filme.codAluguel = aluguel.codAluguel:
        IF aluguel_filme.codItem > iProximoItem THEN
            iProximoItem = aluguel_filme.codItem.
    END.
    iProximoItem = iProximoItem + 1.

    CREATE aluguel_filme.
    ASSIGN aluguel_filme.codAluguel = aluguel.codAluguel
           aluguel_filme.codItem    = iProximoItem.

    DO WITH FRAME f-alugueis:
        ASSIGN aluguel_filme.codfilme
               aluguel_filme.numQuantidade.
    END.

    FIND FIRST filme WHERE filme.codFilme = aluguel_filme.codFilme NO-LOCK NO-ERROR.
    IF AVAIL filme THEN
        ASSIGN aluguel_filme.valTotal = filme.valFilme * aluguel_filme.numQuantidade.
END PROCEDURE.

PROCEDURE pi-update:
    DO WITH FRAME f-dados:
    ASSIGN
        aluguel.datAluguel
        aluguel.codcliente
        aluguel.observacao.
    END.
END PROCEDURE.  

PROCEDURE pi-habilitaaluguel:
     IF c-opcaoaluguel = "upd" THEN DO:

        FIND aluguel_filme
            WHERE ROWID(aluguel_filme) = r-row
            NO-LOCK NO-ERROR.

        IF AVAILABLE aluguel_filme THEN DO:

            FIND FIRST filme
                WHERE filme.codFilme = aluguel_filme.codFilme
                NO-LOCK NO-ERROR.

            IF AVAILABLE filme THEN
                ASSIGN c-NomeFilme = filme.nomFilme.
            ELSE
                ASSIGN c-NomeFilme = "".

            DISPLAY
                aluguel_filme.codFilme
                aluguel_filme.numQuantidade
                aluguel_filme.valTotal
                c-NomeFilme
                WITH FRAME f-alugueis.
        END.
    END.
    ELSE DO:
        CLEAR FRAME f-alugueis.
    END.
    ENABLE
        aluguel_filme.codFilme
        aluguel_filme.numQuantidade
        bt-savealuguel
        bt-cancaluguel
    WITH FRAME f-alugueis.

    WAIT-FOR ENDKEY OF FRAME f-alugueis.
    PAUSE 0.
    HIDE FRAME f-alugueis.
    
    RUN pi-display.
END PROCEDURE.

PROCEDURE pi-updatealuguel:
    FIND aluguel_filme WHERE ROWID(aluguel_filme) = r-row
        EXCLUSIVE-LOCK NO-ERROR.

    IF NOT AVAILABLE aluguel_filme THEN
        RETURN.

    DO WITH FRAME f-alugueis:
        ASSIGN
            aluguel_filme.codFilme
            aluguel_filme.numQuantidade.
    END.

    FIND FIRST filme
        WHERE filme.codFilme = aluguel_filme.codFilme
        NO-LOCK NO-ERROR.

    IF AVAILABLE filme THEN
        aluguel_filme.valTotal =
            filme.valFilme * aluguel_filme.numQuantidade.   
END PROCEDURE.

PROCEDURE pi-deletealuguel:
    FIND aluguel_filme WHERE ROWID(aluguel_filme) = r-row EXCLUSIVE-LOCK NO-ERROR.
    IF NOT AVAIL aluguel_filme THEN DO:
        RETURN.    
    END.
    DELETE aluguel_filme.
    RUN pi-display.
END PROCEDURE.
