/**
 * @description Classe helper para realizar rollup summary em relacionamentos Lookup
 * @author Claude AI
 * @date 2025-11-04
 */
public class LookupRollupSummaryHelper {

    /**
     * @description Calcula o rollup summary de quantidadeDeMeias__c das gavetas para os armários
     * @param gavetaIds Set de IDs das gavetas que foram inseridas, atualizadas ou deletadas
     */
    public static void calcularTotalMeiasArmario(Set<Id> gavetaIds) {
        // Map para armazenar os IDs dos armários que precisam ser atualizados
        Set<Id> armarioIds = new Set<Id>();

        // Buscar as gavetas para identificar os armários relacionados
        List<gaveta__c> gavetas = [
            SELECT Id, armario__c
            FROM gaveta__c
            WHERE Id IN :gavetaIds AND armario__c != null
        ];

        // Coletar os IDs dos armários
        for (gaveta__c gaveta : gavetas) {
            if (gaveta.armario__c != null) {
                armarioIds.add(gaveta.armario__c);
            }
        }

        // Se houver armários para atualizar, calcular o rollup
        if (!armarioIds.isEmpty()) {
            atualizarTotalMeiasArmarios(armarioIds);
        }
    }

    /**
     * @description Calcula o rollup para armários específicos quando gavetas são deletadas
     * @param gavetasAntigas Lista de gavetas antigas (do Trigger.old)
     */
    public static void calcularTotalMeiasArmarioDelete(List<gaveta__c> gavetasAntigas) {
        Set<Id> armarioIds = new Set<Id>();

        // Coletar os IDs dos armários das gavetas deletadas
        for (gaveta__c gaveta : gavetasAntigas) {
            if (gaveta.armario__c != null) {
                armarioIds.add(gaveta.armario__c);
            }
        }

        // Se houver armários para atualizar, calcular o rollup
        if (!armarioIds.isEmpty()) {
            atualizarTotalMeiasArmarios(armarioIds);
        }
    }

    /**
     * @description Identifica armários quando o relacionamento lookup é alterado
     * @param gavetasNovas Lista de gavetas novas (do Trigger.new)
     * @param gavetasAntigas Lista de gavetas antigas (do Trigger.old)
     */
    public static void calcularTotalMeiasArmarioUpdate(List<gaveta__c> gavetasNovas, List<gaveta__c> gavetasAntigas) {
        Set<Id> armarioIds = new Set<Id>();

        // Percorrer as gavetas para identificar mudanças
        for (Integer i = 0; i < gavetasNovas.size(); i++) {
            gaveta__c gavetaNova = gavetasNovas[i];
            gaveta__c gavetaAntiga = gavetasAntigas[i];

            // Se o armário mudou, precisamos atualizar ambos (antigo e novo)
            if (gavetaNova.armario__c != gavetaAntiga.armario__c) {
                if (gavetaAntiga.armario__c != null) {
                    armarioIds.add(gavetaAntiga.armario__c);
                }
                if (gavetaNova.armario__c != null) {
                    armarioIds.add(gavetaNova.armario__c);
                }
            }
            // Se o valor de meias mudou, atualizar o armário atual
            else if (gavetaNova.quantidadeDeMeias__c != gavetaAntiga.quantidadeDeMeias__c) {
                if (gavetaNova.armario__c != null) {
                    armarioIds.add(gavetaNova.armario__c);
                }
            }
        }

        // Se houver armários para atualizar, calcular o rollup
        if (!armarioIds.isEmpty()) {
            atualizarTotalMeiasArmarios(armarioIds);
        }
    }

    /**
     * @description Atualiza o total de meias nos armários especificados
     * @param armarioIds Set de IDs dos armários a serem atualizados
     */
    private static void atualizarTotalMeiasArmarios(Set<Id> armarioIds) {
        // Agregar a soma de quantidadeDeMeias__c por armário
        Map<Id, Decimal> armarioTotalMap = new Map<Id, Decimal>();

        // Buscar todas as gavetas relacionadas aos armários e somar os valores
        AggregateResult[] resultados = [
            SELECT armario__c, SUM(quantidadeDeMeias__c) total
            FROM gaveta__c
            WHERE armario__c IN :armarioIds
            GROUP BY armario__c
        ];

        // Processar os resultados
        for (AggregateResult ar : resultados) {
            Id armarioId = (Id)ar.get('armario__c');
            Decimal total = (Decimal)ar.get('total');
            armarioTotalMap.put(armarioId, total != null ? total : 0);
        }

        // Buscar os armários para atualizar
        List<armario__c> armariosParaAtualizar = [
            SELECT Id, totalMeias__c
            FROM armario__c
            WHERE Id IN :armarioIds
        ];

        // Atualizar os totais
        for (armario__c armario : armariosParaAtualizar) {
            // Se o armário está no map, usar o valor calculado, senão usar 0
            armario.totalMeias__c = armarioTotalMap.containsKey(armario.Id)
                ? armarioTotalMap.get(armario.Id)
                : 0;
        }

        // Realizar o update se houver registros
        if (!armariosParaAtualizar.isEmpty()) {
            update armariosParaAtualizar;
        }
    }
}
