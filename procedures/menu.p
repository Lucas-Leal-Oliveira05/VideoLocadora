ASSIGN CURRENT-WINDOW:WIDTH = 200.

DEF BUTTON bt-cidade LABEL "&Cidades"                   SIZE 15 BY 1.
DEF BUTTON bt-filme LABEL "&Filmes"                     SIZE 15 BY 1.
DEF BUTTON bt-cliente LABEL "C&lientes"                 SIZE 15 BY 1.
DEF BUTTON bt-aluguel LABEL "&Alugueis"                 SIZE 15 BY 1.
DEF BUTTON bt-sair LABEL "&Sair" AUTO-ENDKEY            SIZE 15 BY 1.
DEF BUTTON bt-relCliente LABEL "&Relatorio de clientes" SIZE 30 BY 1.
DEF BUTTON bt-relAluguel LABEL "R&elatorio de alugueis" SIZE 30 BY 1.

DEF FRAME f-menu
    bt-cidade     
    bt-filme      
    bt-cliente    
    bt-aluguel    
    bt-sair SKIP  
    bt-relcliente 
    bt-relAluguel 
    WITH WIDTH 81 TITLE "Menu" 
        VIEW-AS DIALOG-BOX.
        
ON 'choose':U OF bt-cidade DO:
    RUN c:/videolocadora/procedures/cidades.p.
END.

ON 'choose':U OF bt-filme DO:
    RUN c:/videolocadora/procedures/filmes.p.
END.

ON 'choose':U OF bt-cliente DO:
    RUN c:/videolocadora/procedures/clientes.p.
END.

ON 'choose':U OF bt-aluguel DO:
    RUN c:/videolocadora/procedures/alugueis.p.
END.

ON 'choose':U OF bt-relCliente DO:
    RUN c:/videolocadora/procedures/relatorio_cliente.p.    
END.

ON 'choose':U OF bt-relaluguel DO:
    RUN c:/videolocadora/procedures/relatorio_aluguel.p.
END.
        
//comandos ----------------------------------------------------------------   
RUN pi-habilita.    
WAIT-FOR ENDKEY OF FRAME f-menu.
//

PROCEDURE pi-habilita:
    ENABLE 
        bt-cidade
        bt-filme
        bt-cliente
        bt-aluguel
        bt-sair SKIP
        bt-relcliente
        bt-relAluguel WITH FRAME f-menu.
END PROCEDURE.
