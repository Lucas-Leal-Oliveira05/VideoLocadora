USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

{c:/videolocadora/includes/buttons.i}

DEF FRAME f-dados
    bt-first AT ROW 1.5 COL 2 bt-prev bt-next bt-last bt-add bt-upd 
        bt-del bt-save bt-canc bt-export 
    bt-sair SKIP
    cidade.codcidade AT 20 SKIP
    cidade.nomcidade AT 20 SKIP
    cidade.coduf     AT 20
    WITH SIDE-LABELS THREE-D WIDTH 140 VIEW-AS DIALOG-BOX TITLE "Manutencao de cidades".


{c:/videolocadora/includes/crud.i &tabela = cidade
                                  &codigo = codcidade
                                  &seq = codcidade} 
    
WAIT-FOR ENDKEY OF FRAME f-dados.

PROCEDURE pi-display:
    IF AVAIL cidade THEN DO:
        DISP cidade WITH FRAME f-dados.
    END.
END PROCEDURE.

PROCEDURE pi-habilita-campos:
    ENABLE cidade.nomcidade
           cidade.coduf WITH FRAME f-dados.
END PROCEDURE.

PROCEDURE pi-valida-assign:
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-valida-delete:
    IF CAN-FIND(FIRST cliente WHERE cliente.codcidade = cidade.codcidade) THEN DO:
        MESSAGE "Esta cidade esta sendo utilizada por um cliente" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "erro".
    END.
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-create:
    CREATE cidade.
    ASSIGN cidade.codcidade = i-codigo.
    DO WITH FRAME f-dados:
        ASSIGN cidade EXCEPT codcidade.
    END.
END PROCEDURE.

PROCEDURE pi-update:
    DO WITH FRAME f-dados:
        ASSIGN cidade EXCEPT codcidade.
    END.
END PROCEDURE.
