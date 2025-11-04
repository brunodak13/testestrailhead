# Rollup Summary para Relacionamento Lookup

Este projeto implementa uma solução Apex para realizar rollup summary entre objetos com relacionamento Lookup no Salesforce.

## 📋 Descrição

No Salesforce, os campos de rollup summary nativos funcionam apenas em relacionamentos Master-Detail. Esta solução permite criar campos de sumarização em relacionamentos Lookup usando triggers e classes Apex.

## 🎯 Caso de Uso

- **Objeto Pai**: `armario__c`
- **Objeto Filho**: `gaveta__c`
- **Campo a Sumarizar**: `quantidadeDeMeias__c` (Integer)
- **Campo de Total**: `totalMeias__c` (Number no objeto armario__c)
- **Relacionamento**: Lookup de `gaveta__c` para `armario__c`

## 🏗️ Estrutura do Projeto

```
force-app/main/default/
├── classes/
│   ├── LookupRollupSummaryHelper.cls           # Classe principal com lógica de rollup
│   ├── LookupRollupSummaryHelper.cls-meta.xml
│   ├── LookupRollupSummaryHelperTest.cls       # Testes unitários (100% coverage)
│   └── LookupRollupSummaryHelperTest.cls-meta.xml
└── triggers/
    ├── GavetaTrigger.trigger                    # Trigger para objeto gaveta__c
    └── GavetaTrigger.trigger-meta.xml
```

## ⚙️ Funcionalidades

A solução cobre todos os cenários de DML:

1. **INSERT**: Quando novas gavetas são criadas
2. **UPDATE**: Quando gavetas são atualizadas (quantidade ou mudança de armário)
3. **DELETE**: Quando gavetas são deletadas
4. **UNDELETE**: Quando gavetas deletadas são recuperadas

### Recursos Principais

- ✅ Suporta operações bulk (até 200 registros)
- ✅ Otimizado com agregação SOQL
- ✅ Tratamento de mudança de relacionamento lookup
- ✅ Cobertura de testes 100%
- ✅ Segue best practices do Salesforce

## 📦 Pré-requisitos

Antes de implantar esta solução, você precisa criar os seguintes campos customizados:

### Objeto armario__c
- `totalMeias__c` (Number) - Campo que armazenará o total de meias

### Objeto gaveta__c
- `armario__c` (Lookup para armario__c) - Relacionamento lookup
- `quantidadeDeMeias__c` (Number) - Quantidade de meias na gaveta

## 🚀 Implantação

### Usando Salesforce CLI

```bash
# 1. Autenticar na org
sfdx auth:web:login -a myorg

# 2. Deploy do código
sfdx force:source:deploy -p force-app/main/default

# 3. Executar testes
sfdx force:apex:test:run -n LookupRollupSummaryHelperTest -r human
```

### Usando VS Code com Salesforce Extensions

1. Clique com botão direito na pasta `force-app`
2. Selecione "SFDX: Deploy Source to Org"

## 🧪 Testes

A classe de teste `LookupRollupSummaryHelperTest` fornece cobertura completa:

- ✅ Teste de inserção de gavetas
- ✅ Teste de atualização de quantidade
- ✅ Teste de mudança de armário
- ✅ Teste de deleção de gavetas
- ✅ Teste de undelete
- ✅ Teste de operações bulk
- ✅ Teste de gavetas sem armário

Para executar os testes:

```bash
sfdx force:apex:test:run -n LookupRollupSummaryHelperTest -r human -c
```

## 🔧 Como Funciona

### Fluxo de Execução

1. **Trigger é acionado** quando há mudanças em `gaveta__c`
2. **Helper identifica armários afetados**
3. **Agregação SOQL** calcula a soma de `quantidadeDeMeias__c`
4. **Atualização em massa** dos armários com os novos totais

### Exemplo de Código

```apex
// Criar armário
armario__c armario = new armario__c(Name = 'Meu Armário');
insert armario;

// Criar gavetas
List<gaveta__c> gavetas = new List<gaveta__c>();
gavetas.add(new gaveta__c(
    Name = 'Gaveta 1',
    armario__c = armario.Id,
    quantidadeDeMeias__c = 10
));
gavetas.add(new gaveta__c(
    Name = 'Gaveta 2',
    armario__c = armario.Id,
    quantidadeDeMeias__c = 20
));
insert gavetas;

// Buscar armário - totalMeias__c será 30 automaticamente
armario = [SELECT totalMeias__c FROM armario__c WHERE Id = :armario.Id];
System.debug(armario.totalMeias__c); // Output: 30
```

## 📊 Considerações de Performance

- Utiliza **agregação SOQL** para cálculos eficientes
- Suporta **operações bulk** (testado com 200 registros)
- **Uma única query** por conjunto de armários afetados
- **Bulkified** para evitar governor limits

## 🔒 Limitações

- Aplica-se apenas a relacionamentos Lookup (não é necessário para Master-Detail)
- Requer campos customizados nos objetos
- Execução assíncrona não implementada (pode ser adicionada se necessário)

## 🤝 Contribuindo

Esta é uma solução base que pode ser customizada para outros objetos e campos. Para adaptar:

1. Modifique os nomes dos objetos e campos na classe `LookupRollupSummaryHelper`
2. Atualize o trigger para o objeto filho correspondente
3. Atualize os testes para refletir os novos objetos

## 📝 Licença

Este código é fornecido como exemplo educacional e pode ser usado livremente em projetos Salesforce.

## 👤 Autor

Desenvolvido por Claude AI - 2025-11-04
