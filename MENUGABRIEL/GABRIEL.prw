#include "protheus.ch"


User Function GABRIEL()

/*Local oSX3 := Nil 
Local aResps := {}
Local aPergs := {}
Local cResposta := ""

aAdd(aPergs, {1, "Informe o campo da SX3:",Space(10),"","",,"",50,.T.})
While Parambox(aPergs, "", @aResps, , , .T., , , , , .F., .F.)
    oSX3 := SX3Dados():New(aResps[1])
    cResposta := "Campo: " + oSX3:cCampo + CRLF
    cResposta += "Titulo: " + oSX3:cTitulo + CRLF
    cResposta += "Tamanho: " + cValToChar(oSX3:nTamanho) + CRLF
    cResposta += "Decimal: " + cValToChar(oSX3:nDecimal) + CRLF
    cResposta += "Picture: " + oSX3:cPicture + CRLF
    cResposta += "Usado: " + cValToChar(oSX3:lUsado) + CRLF
    cResposta += "Trigger:" + cValToChar(oSX3:lTrigger) + CRLF
    cResposta += "Folder: " + oSX3:cFolder + CRLF

    Alert(cResposta)
Freeobj(oSX3) 
EndDO

Return*/

U_xValidCred()

User Function xVLCRCLI()

Local cCodCli := PARAMIXB[1]
Local nValPed := PARAMIXB[3]
Local lRet := .F.
Local nLC := 0
Local nSalPedL := 0
Local nSalDup := 0
Local cRisco := ""
Local nDAtraso := 15

SA1->(DbSetOrder(1))
If SA1->(DbSeek(xFilial("SA1") + cCodCli))
cRisco := Alltrim(SA1->A1_RISCO)
While ! Sa1->(EOF()) .AND. SA1->A1_COD == cCodCli
 If SA1->A1_VENCLC >= Date()
 nLC += SA1->A1_LC
 nSalPedL += SA1->A1_SALPEDL
    nSalDup += SA1->A1_SALDUP
    EndIf

    SA1->(DbSkip())
EndDo
EndIf 




