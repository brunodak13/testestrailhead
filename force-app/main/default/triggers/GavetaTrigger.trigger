/**
 * @description Trigger para o objeto gaveta__c para realizar rollup summary para armario__c
 * @author Claude AI
 * @date 2025-11-04
 */
trigger GavetaTrigger on gaveta__c (after insert, after update, after delete, after undelete) {

    if (Trigger.isAfter) {
        if (Trigger.isInsert || Trigger.isUndelete) {
            // Quando gavetas são inseridas ou recuperadas (undelete)
            Set<Id> gavetaIds = Trigger.newMap.keySet();
            LookupRollupSummaryHelper.calcularTotalMeiasArmario(gavetaIds);
        }
        else if (Trigger.isUpdate) {
            // Quando gavetas são atualizadas
            LookupRollupSummaryHelper.calcularTotalMeiasArmarioUpdate(
                Trigger.new,
                Trigger.old
            );
        }
        else if (Trigger.isDelete) {
            // Quando gavetas são deletadas
            LookupRollupSummaryHelper.calcularTotalMeiasArmarioDelete(Trigger.old);
        }
    }
}
