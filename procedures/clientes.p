USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

{c:/videolocadora/includes/buttons.i}

DEF VAR c-Nomecidade AS CHAR LABEL "Cidade" FORMAT "X(40)" NO-UNDO.

DEF FRAME f-dados
    bt-first AT ROW 1.5 COL 2 bt-prev bt-next bt-last bt-add bt-upd 
        bt-del bt-save bt-canc bt-export 
    bt-sair SKIP
    cliente.codcliente  AT 20 SKIP
    cliente.Nomcliente  AT 20 SKIP
    cliente.codendereco AT 20
    cliente.codcidade   AT 20 c-nomecidade SKIP
    cliente.observacao  AT 20
    WITH SIDE-LABELS THREE-D WIDTH 140 VIEW-AS DIALOG-BOX TITLE "Manutencao de clientes".


{c:/videolocadora/includes/crud.i &tabela = cliente
                                  &codigo = codcliente
                                  &seq = codcliente} 

ON 'leave':U OF cliente.codcidade IN FRAME f-dados DO:
    DEFINE VARIABLE i-Cod AS INTEGER NO-UNDO.    
    i-Cod = INTEGER(SELF:SCREEN-VALUE) NO-ERROR.

    FIND FIRST cidade
        WHERE cidade.codcidade = i-Cod NO-LOCK NO-ERROR.

    IF AVAILABLE cidade THEN DO:
        ASSIGN c-Nomecidade = cidade.nomcidade.

        DISPLAY c-Nomecidade WITH FRAME f-dados.
    END.
    ELSE DO:
        DISPLAY "" @ c-nomecidade WITH FRAME f-dados.
    END.
END.                                  
                                  
WAIT-FOR ENDKEY OF FRAME f-dados.

PROCEDURE pi-habilita-campos:
    ENABLE cliente.nomcliente
           cliente.codendereco
           cliente.codcidade
           cliente.observacao WITH FRAME f-dados.
END PROCEDURE.

PROCEDURE pi-display:
    IF AVAIL cliente THEN DO:
        FIND FIRST cidade WHERE cidade.codcidade = cliente.codcidade NO-LOCK NO-ERROR.
        IF AVAIL cidade THEN DO:
            ASSIGN c-nomecidade = cidade.nomcidade.    
        END.
        ELSE DO:
            ASSIGN c-nomecidade = "Cidade nao encontrada".
        END.
        DISP cliente.codcliente
             cliente.nomcliente
             cliente.codendereco
             cliente.codcidade
             c-nomecidade
             cliente.observacao WITH FRAME f-dados.
    END.
END PROCEDURE.

PROCEDURE pi-valida-assign:
    DEFINE VARIABLE iCidade AS INTEGER NO-UNDO.
    iCidade = INTEGER(cliente.codcidade:SCREEN-VALUE IN FRAME f-dados) NO-ERROR.
    IF CAN-FIND(FIRST cidade WHERE cidade.codcidade = iCidade) THEN DO:
        RETURN "ok".    
    END.
    ELSE DO:
        MESSAGE "Cidade nao encontrada" VIEW-AS ALERT-BOX ERROR.
        RETURN "erro".
    END.
END PROCEDURE.

PROCEDURE pi-valida-delete:
    IF CAN-FIND(FIRST aluguel WHERE aluguel.codcliente = cliente.codcliente) THEN DO:
        MESSAGE "Este cliente possui alugueis em aberto" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "erro".
    END.
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-create:
    CREATE cliente.
    ASSIGN cliente.codcliente = i-codigo.
    DO WITH FRAME f-dados:
        ASSIGN cliente EXCEPT codcliente.
    END.
END PROCEDURE.

PROCEDURE pi-update:
    DO WITH FRAME f-dados:
        ASSIGN cliente EXCEPT codcliente.
    END.
END PROCEDURE.
