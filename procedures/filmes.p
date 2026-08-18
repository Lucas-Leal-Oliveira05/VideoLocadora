USING PROGRESS.json.ObjectModel.JsonObject.
USING PROGRESS.json.ObjectModel.JsonArray.

{c:/videolocadora/includes/buttons.i}

DEF FRAME f-dados
    bt-first AT ROW 1.5 COL 2 bt-prev bt-next bt-last bt-add bt-upd 
        bt-del bt-save bt-canc bt-export 
    bt-sair SKIP
    filme.codfilme  AT ROW 3 COL 20 COLON-ALIGNED
    filme.Nomfilme  AT ROW 4 COL 20 COLON-ALIGNED
    filme.genero    AT ROW 5 COL 20 COLON-ALIGNED
    filme.valfilme  AT ROW 6 COL 20 COLON-ALIGNED
    filme.sinopse LABEL "Sinopse" 
        VIEW-AS EDITOR SIZE 70 BY 4 
            AT ROW 7 COL 20 COLON-ALIGNED  
    WITH SIDE-LABELS THREE-D WIDTH 190 VIEW-AS DIALOG-BOX TITLE "Manutencao de filmes".


{c:/videolocadora/includes/crud.i &tabela=filme
                                  &codigo=codfilme
                                  &SEQ=codfilme
                                  &editor = YES} 
    
WAIT-FOR ENDKEY OF FRAME f-dados.

PROCEDURE pi-habilita-campos:
    ENABLE filme.nomfilme
           filme.genero
           filme.valfilme
           filme.sinopse WITH FRAME f-dados.
END PROCEDURE.

PROCEDURE pi-valida-assign:
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-display:
    IF AVAIL filme THEN DO:
        DISP filme.codfilme 
             filme.nomfilme
             filme.genero
             filme.valfilme
             filme.sinopse
                WITH FRAME f-dados.
    END.
END PROCEDURE.


PROCEDURE pi-valida-delete:
    IF CAN-FIND(FIRST aluguel_filme WHERE aluguel_filme.codfilme = filme.codfilme) THEN DO:
        MESSAGE "Existem alugueis em aberto com este filme" 
            VIEW-AS ALERT-BOX ERROR.
        RETURN "erro".
    END.
    RETURN "ok".
END PROCEDURE.

PROCEDURE pi-create:
    CREATE filme.
    ASSIGN filme.codfilme = i-codigo.
    DO WITH FRAME f-dados:
        ASSIGN filme EXCEPT codfilme.
    END.
END PROCEDURE.  

PROCEDURE pi-update:
    DO WITH FRAME f-dados:
        ASSIGN filme EXCEPT codfilme.
    END.
END PROCEDURE.
