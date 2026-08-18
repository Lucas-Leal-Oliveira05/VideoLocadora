ASSIGN CURRENT-WINDOW:WIDTH = 200.

DEF VAR i-codigo AS INTEGER NO-UNDO.
DEF VAR c-opcao AS CHARACTER NO-UNDO.
DEF VAR l-telaaluguel AS LOGICAL NO-UNDO INITIAL NO.
DEF VAR l-editor AS LOGICAL NO-UNDO INITIAL NO.

DEF QUERY q-query FOR {&tabela} SCROLLING.


ON 'choose':U OF bt-first DO:
    RUN pi-registro ("first").
END.

ON 'choose':U OF bt-prev DO:
    RUN pi-registro ("prev").
END.

ON 'choose':U OF bt-next DO:
    RUN pi-registro ("next").
END.

ON 'choose':U OF bt-last DO:
    RUN pi-registro ("last").
END.

ON 'choose':U OF bt-add DO:
    ASSIGN c-opcao = "add".
    ASSIGN i-codigo = NEXT-VALUE({&seq}).
    CLEAR FRAME f-dados.
    &IF defined(editor) &then
        filme.sinopse:SCREEN-VALUE IN FRAME f-dados = "".
    &endif
    DISP i-codigo @ {&tabela}.{&codigo} WITH FRAME f-dados.
    RUN pi-habilita-campos.
    RUN pi-habilita ("add").
END.

ON 'choose':U OF bt-upd DO:
   ASSIGN c-opcao = "upd".
   RUN pi-habilita ("upd").
   RUN pi-habilita-campos.
END.

ON 'choose':U OF bt-canc DO:
    RUN pi-habilita ("").
    APPLY "choose" TO bt-prev.    
END.

ON 'choose':U OF bt-save DO:
    RUN pi-habilita ("").
    RUN pi-salva (c-opcao).    
END.

ON 'choose':U OF bt-del DO:
    RUN pi-deleta.             
END.

ON 'choose':U OF bt-export DO:
    RUN pi-exportar.
END.
    
    

OPEN QUERY q-query FOR EACH {&tabela} NO-LOCK.
ASSIGN c-opcao = "". 
RUN pi-habilita ("").
APPLY "choose" TO bt-first.

// procedures -----------------------------------------------------------------------
PROCEDURE pi-registro:
    DEF INPUT PARAM c-Acao AS CHAR NO-UNDO.
    CASE c-Acao:
        WHEN "first" THEN DO:
            GET FIRST q-query.
            END.
        WHEN "prev" THEN DO:
            GET PREV q-query.
            IF NOT AVAIL {&tabela} THEN DO:
                APPLY "choose" TO bt-first IN FRAME f-dados.
            END.     
        END.
        WHEN "next" THEN DO:
            GET NEXT q-query.
            IF NOT AVAIL {&tabela} THEN DO:
                APPLY "choose" TO bt-last IN FRAME f-dados.
            END.    
        END.
        WHEN "last" THEN DO:
            GET LAST q-query.    
        END.
    END CASE.
    RUN pi-display.

END PROCEDURE.
   
PROCEDURE pi-habilita:
    DEF INPUT PARAM c-habilita AS CHAR NO-UNDO.
    IF c-habilita = "add"
    OR c-habilita = "upd" THEN DO:
        DISABLE bt-first bt-prev bt-next bt-last bt-add bt-upd bt-del bt-export bt-sair WITH FRAME f-dados.
        &IF defined(botoesbr) &then 
            DISABLE bt-addbr
                    bt-updbr
                    bt-delbr
                    br-alugados
                    WITH FRAME f-dados.    
        &ENDif
        ENABLE bt-save bt-canc WITH FRAME f-dados.
    END.
    ELSE DO:
        DISABLE ALL WITH FRAME f-dados.
        ENABLE bt-first bt-prev bt-next bt-last bt-add bt-upd bt-del bt-export bt-sair WITH FRAME f-dados.
        &IF defined(botoesbr) &THEN 
            ENABLE bt-addbr
                   bt-updbr
                   bt-delbr
                   br-alugados
                   WITH FRAME f-dados.
        &ENDif
    END.
END PROCEDURE.

PROCEDURE pi-salva:
    DEF INPUT PARAM c-acao AS CHAR NO-UNDO.
    DEF VAR r-atual AS ROWID NO-UNDO.

    CASE c-acao:
        WHEN "add" THEN DO WITH FRAME f-dados:
            RUN pi-valida-assign NO-ERROR.
            IF RETURN-VALUE = "ok" THEN DO:
                RUN pi-create.
                RUN pi-rpquery.
                APPLY "choose" TO bt-last IN FRAME f-dados.
            END.
        END.

        WHEN "upd" THEN DO WITH FRAME f-dados:
            RUN pi-valida-assign.
            IF RETURN-VALUE = "ok" THEN DO:
                FIND CURRENT {&tabela} EXCLUSIVE-LOCK NO-ERROR.
                IF AVAIL {&tabela} THEN DO:
                    ASSIGN r-atual = ROWID({&tabela}).
                    RUN pi-update.
                    RUN pi-rpquery.

                    /* reposiciona a query na mesma linha que estava sendo editada */
                    GET FIRST q-query.
                    DO WHILE AVAILABLE {&tabela}:
                        IF ROWID({&tabela}) = r-atual THEN
                            LEAVE.
                        GET NEXT q-query.
                    END.

                    IF AVAILABLE {&tabela} THEN
                        RUN pi-display.
                END.
            END.
        END.
    END CASE.
END PROCEDURE.

PROCEDURE pi-deleta:
    DEF VAR l-resp AS LOGICAL NO-UNDO INITIAL NO.
    MESSAGE "Deseja eliminar este registro ?" UPDATE l-resp 
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO TITLE "Exclusao".
    IF l-resp = YES THEN DO:
        RUN pi-valida-delete.
        IF RETURN-VALUE = "ok" THEN DO:
            FIND CURRENT {&tabela} EXCLUSIVE-LOCK NO-ERROR.
            IF AVAIL {&tabela} THEN DO:
                &IF defined(botoesbr) &THEN
                    FOR EACH {&tabeladel}
                        WHERE {&tabeladel}.{&codigodel} = {&tabela}.{&codigo} EXCLUSIVE-LOCK:
                        DELETE {&tabeladel}.
                    END.
                &ENDIF
                DELETE {&tabela}.
            END.    
            RUN pi-rpquery. 
            APPLY "choose" TO bt-prev IN FRAME f-dados.  
        END.
    END.    
END PROCEDURE.
    
        
PROCEDURE pi-rpquery:
    CLOSE QUERY q-query.
    OPEN QUERY q-query FOR EACH {&tabela} NO-LOCK.
END PROCEDURE.

PROCEDURE pi-exportar:
    DEFINE VARIABLE h-buffer AS HANDLE    NO-UNDO.
    DEFINE VARIABLE h-campo  AS HANDLE    NO-UNDO.
    DEFINE VARIABLE i        AS INTEGER   NO-UNDO.
    DEFINE VARIABLE c-linha  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-pasta  AS CHARACTER NO-UNDO INITIAL "c:\videolocadora\export\".
    DEFINE VARIABLE c-csv    AS CHARACTER NO-UNDO.
    DEFINE VARIABLE c-json   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oObj     AS JsonObject NO-UNDO.
    DEFINE VARIABLE aList    AS JsonArray  NO-UNDO.

    OS-CREATE-DIR VALUE(c-pasta).

    h-buffer = BUFFER {&tabela}:HANDLE.

    ASSIGN
        c-csv  = c-pasta + "{&tabela}.csv"
        c-json = c-pasta + "{&tabela}.json".

    OUTPUT TO VALUE(c-csv).

    c-linha = "".
    DO i = 1 TO h-buffer:NUM-FIELDS:
        h-campo = h-buffer:BUFFER-FIELD(i).
        c-linha = c-linha + (IF i > 1 THEN ";" ELSE "") + h-campo:NAME.
    END.
    PUT UNFORMATTED c-linha SKIP.

    FOR EACH {&tabela} NO-LOCK:
        c-linha = "".
        DO i = 1 TO h-buffer:NUM-FIELDS:
            h-campo = h-buffer:BUFFER-FIELD(i).
            c-linha = c-linha + (IF i > 1 THEN ";" ELSE "")
                   + REPLACE(STRING(h-campo:BUFFER-VALUE()), ";", ",").
        END.
        PUT UNFORMATTED c-linha SKIP.
    END.

    OUTPUT CLOSE.

    aList = NEW JsonArray().

    FOR EACH {&tabela} NO-LOCK:
        oObj = NEW JsonObject().
        DO i = 1 TO h-buffer:NUM-FIELDS:
            h-campo = h-buffer:BUFFER-FIELD(i).
            CASE h-campo:DATA-TYPE:
                WHEN "INTEGER" THEN
                    oObj:ADD(h-campo:NAME, INTEGER(h-campo:BUFFER-VALUE())).
                WHEN "DECIMAL" THEN
                    oObj:ADD(h-campo:NAME, DECIMAL(h-campo:BUFFER-VALUE())).
                WHEN "LOGICAL" THEN
                    oObj:ADD(h-campo:NAME, LOGICAL(h-campo:BUFFER-VALUE())).
                WHEN "DATE" THEN
                    oObj:ADD(h-campo:NAME, DATE(h-campo:BUFFER-VALUE())).
                OTHERWISE
                    oObj:ADD(h-campo:NAME, STRING(h-campo:BUFFER-VALUE())).
            END CASE.
        END.
        aList:ADD(oObj).
    END.

    aList:WriteFile(c-json, YES).

    DELETE OBJECT aList.

    MESSAGE "Exportacao concluida!" VIEW-AS ALERT-BOX INFO.
    
    OS-COMMAND NO-WAIT VALUE("notepad " + c-csv).
    OS-COMMAND NO-WAIT VALUE("notepad " + c-json).
END PROCEDURE.
