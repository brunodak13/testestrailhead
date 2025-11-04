/**
 * @description Classe de teste para LookupRollupSummaryHelper
 * @author Claude AI
 * @date 2025-11-04
 */
@isTest
private class LookupRollupSummaryHelperTest {

    /**
     * @description Setup de dados de teste
     */
    @testSetup
    static void setupTestData() {
        // Criar armários de teste
        List<armario__c> armarios = new List<armario__c>();
        for (Integer i = 1; i <= 3; i++) {
            armarios.add(new armario__c(
                Name = 'Armário ' + i,
                totalMeias__c = 0
            ));
        }
        insert armarios;

        // Criar gavetas de teste
        List<gaveta__c> gavetas = new List<gaveta__c>();

        // Armário 1: 3 gavetas com 10, 20, 30 meias (total: 60)
        gavetas.add(new gaveta__c(
            Name = 'Gaveta 1-1',
            armario__c = armarios[0].Id,
            quantidadeDeMeias__c = 10
        ));
        gavetas.add(new gaveta__c(
            Name = 'Gaveta 1-2',
            armario__c = armarios[0].Id,
            quantidadeDeMeias__c = 20
        ));
        gavetas.add(new gaveta__c(
            Name = 'Gaveta 1-3',
            armario__c = armarios[0].Id,
            quantidadeDeMeias__c = 30
        ));

        // Armário 2: 2 gavetas com 15, 25 meias (total: 40)
        gavetas.add(new gaveta__c(
            Name = 'Gaveta 2-1',
            armario__c = armarios[1].Id,
            quantidadeDeMeias__c = 15
        ));
        gavetas.add(new gaveta__c(
            Name = 'Gaveta 2-2',
            armario__c = armarios[1].Id,
            quantidadeDeMeias__c = 25
        ));

        insert gavetas;
    }

    /**
     * @description Testa a inserção de gavetas e o cálculo do rollup
     */
    @isTest
    static void testInsertGavetas() {
        // Buscar armário de teste
        armario__c armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Name = 'Armário 1' LIMIT 1];

        // Verificar que o rollup foi calculado corretamente
        System.assertEquals(60, armario.totalMeias__c, 'O total de meias deveria ser 60');

        // Inserir nova gaveta
        Test.startTest();
        gaveta__c novaGaveta = new gaveta__c(
            Name = 'Gaveta 1-4',
            armario__c = armario.Id,
            quantidadeDeMeias__c = 40
        );
        insert novaGaveta;
        Test.stopTest();

        // Verificar que o total foi atualizado
        armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario.Id];
        System.assertEquals(100, armario.totalMeias__c, 'O total de meias deveria ser 100 após inserção');
    }

    /**
     * @description Testa a atualização de gavetas e o recálculo do rollup
     */
    @isTest
    static void testUpdateGavetas() {
        // Buscar gaveta e armário de teste
        gaveta__c gaveta = [SELECT Id, armario__c, quantidadeDeMeias__c FROM gaveta__c WHERE Name = 'Gaveta 1-1' LIMIT 1];
        armario__c armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :gaveta.armario__c];

        // Verificar valor inicial
        System.assertEquals(60, armario.totalMeias__c, 'O total inicial de meias deveria ser 60');

        // Atualizar quantidade de meias
        Test.startTest();
        gaveta.quantidadeDeMeias__c = 50; // Era 10, agora 50 (diferença de +40)
        update gaveta;
        Test.stopTest();

        // Verificar que o total foi atualizado
        armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario.Id];
        System.assertEquals(100, armario.totalMeias__c, 'O total de meias deveria ser 100 após update');
    }

    /**
     * @description Testa a mudança de armário de uma gaveta
     */
    @isTest
    static void testMudarArmarioGaveta() {
        // Buscar gavetas e armários de teste
        gaveta__c gaveta = [SELECT Id, armario__c, quantidadeDeMeias__c FROM gaveta__c WHERE Name = 'Gaveta 1-1' LIMIT 1];
        armario__c armario1 = [SELECT Id, totalMeias__c FROM armario__c WHERE Name = 'Armário 1' LIMIT 1];
        armario__c armario3 = [SELECT Id, totalMeias__c FROM armario__c WHERE Name = 'Armário 3' LIMIT 1];

        // Verificar valores iniciais
        System.assertEquals(60, armario1.totalMeias__c, 'Armário 1 deveria ter 60 meias');
        System.assertEquals(0, armario3.totalMeias__c, 'Armário 3 deveria ter 0 meias');

        // Mover gaveta do Armário 1 para Armário 3
        Test.startTest();
        gaveta.armario__c = armario3.Id;
        update gaveta;
        Test.stopTest();

        // Verificar que ambos os armários foram atualizados
        armario1 = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario1.Id];
        armario3 = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario3.Id];

        System.assertEquals(50, armario1.totalMeias__c, 'Armário 1 deveria ter 50 meias (perdeu 10)');
        System.assertEquals(10, armario3.totalMeias__c, 'Armário 3 deveria ter 10 meias (ganhou 10)');
    }

    /**
     * @description Testa a deleção de gavetas e o recálculo do rollup
     */
    @isTest
    static void testDeleteGavetas() {
        // Buscar gaveta e armário de teste
        gaveta__c gaveta = [SELECT Id, armario__c, quantidadeDeMeias__c FROM gaveta__c WHERE Name = 'Gaveta 1-1' LIMIT 1];
        armario__c armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :gaveta.armario__c];

        // Verificar valor inicial
        System.assertEquals(60, armario.totalMeias__c, 'O total inicial de meias deveria ser 60');

        // Deletar gaveta
        Test.startTest();
        delete gaveta;
        Test.stopTest();

        // Verificar que o total foi atualizado
        armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario.Id];
        System.assertEquals(50, armario.totalMeias__c, 'O total de meias deveria ser 50 após deleção');
    }

    /**
     * @description Testa o undelete de gavetas
     */
    @isTest
    static void testUndeleteGavetas() {
        // Buscar gaveta e armário de teste
        gaveta__c gaveta = [SELECT Id, armario__c, quantidadeDeMeias__c FROM gaveta__c WHERE Name = 'Gaveta 1-1' LIMIT 1];
        Id armarioId = gaveta.armario__c;

        // Deletar gaveta
        delete gaveta;

        // Verificar valor após deleção
        armario__c armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armarioId];
        System.assertEquals(50, armario.totalMeias__c, 'O total deveria ser 50 após deleção');

        // Recuperar gaveta
        Test.startTest();
        undelete gaveta;
        Test.stopTest();

        // Verificar que o total foi restaurado
        armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armarioId];
        System.assertEquals(60, armario.totalMeias__c, 'O total de meias deveria ser 60 após undelete');
    }

    /**
     * @description Testa múltiplas gavetas sendo inseridas em bulk
     */
    @isTest
    static void testBulkInsert() {
        // Buscar armário de teste
        armario__c armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Name = 'Armário 3' LIMIT 1];

        // Criar múltiplas gavetas
        List<gaveta__c> gavetas = new List<gaveta__c>();
        for (Integer i = 1; i <= 200; i++) {
            gavetas.add(new gaveta__c(
                Name = 'Gaveta Bulk ' + i,
                armario__c = armario.Id,
                quantidadeDeMeias__c = 5
            ));
        }

        Test.startTest();
        insert gavetas;
        Test.stopTest();

        // Verificar que o total foi calculado corretamente (200 * 5 = 1000)
        armario = [SELECT Id, totalMeias__c FROM armario__c WHERE Id = :armario.Id];
        System.assertEquals(1000, armario.totalMeias__c, 'O total de meias deveria ser 1000 após bulk insert');
    }

    /**
     * @description Testa gaveta sem armário relacionado
     */
    @isTest
    static void testGavetaSemArmario() {
        Test.startTest();
        // Inserir gaveta sem armário
        gaveta__c gaveta = new gaveta__c(
            Name = 'Gaveta Órfã',
            quantidadeDeMeias__c = 100
        );
        insert gaveta;
        Test.stopTest();

        // Verificar que não houve erro e a gaveta foi criada
        gaveta__c gavetaInserida = [SELECT Id, Name FROM gaveta__c WHERE Id = :gaveta.Id];
        System.assertNotEquals(null, gavetaInserida, 'Gaveta sem armário deveria ser criada sem erros');
    }
}
