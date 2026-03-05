@IsTest
global class ACA_ToolingClientMock extends ACA_ToolingClient {
  public override ToolingQueryResult query(String soql) {
    ToolingQueryResult out = new ToolingQueryResult();
    if (soql.contains('FROM FlowDefinitionView')) {
      out.records.add(new Map<String,Object>{
        'ApiName' => 'ACA_Sample_Account_Flow',
        'Label' => 'ACA Sample Account Flow',
        'ProcessType' => 'Workflow',
        'TriggerType' => 'RecordAfterSave',
        'ObjectType' => 'Account',
        'ActiveVersionId' => '301000000000001AAA'
      });
      return out;
    }
    if (soql.contains('FROM ApexTrigger')) {
      out.records.add(new Map<String,Object>{
        'Name' => 'ACA_AccountOscillator',
        'Status' => 'Active',
        'Body' =>
          'trigger ACA_AccountOscillator on Account (before update) {' +
          '  for (Account a : Trigger.new) {' +
          '    if (a.ACA_Flag__c == true) { a.ACA_Toggle__c = !a.ACA_Toggle__c; }' +
          '  }' +
          '}'
      });
      return out;
    }
    return out;
  }

  public override Map<String, Object> getSObject(String sobjectName, Id id) {
    return new Map<String,Object>{
      'Id' => String.valueOf(id),
      'Metadata' => new Map<String,Object>{
        'assignments' => new List<Object>{
          new Map<String,Object>{
            'assignToReference' => '$Record.ACA_Flag__c',
            'value' => new Map<String,Object>{ 'stringValue' => 'true' }
          }
        },
        'decisions' => new List<Object>{
          new Map<String,Object>{
            'rules' => new List<Object>{
              new Map<String,Object>{
                'conditions' => new List<Object>{
                  new Map<String,Object>{ 'leftValueReference' => '$Record.ACA_Toggle__c' }
                }
              }
            }
          }
        }
      }
    };
  }
}
