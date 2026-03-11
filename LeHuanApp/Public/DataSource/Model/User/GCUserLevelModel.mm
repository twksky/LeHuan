//
//  GCUserLevelModel.m
//  GCPublic
//
//  Created by apple on 2022/4/20.
//

#import "GCUserLevelModel.h"
#import "Model+WCDB.h"
#import <YYModel/YYModel.h>
#import "NSDate+Ext.h"

@implementation GCUserLevelModel

- (id)archivedWCTValue {

    return [self yy_modelToJSONString];
}

+ (WCTColumnType)columnTypeForWCDB {

    return WCTColumnTypeString;    // 类型为String
}

+ (instancetype)unarchiveWithWCTValue:(WCTValue *)value {

    return value ? [GCUserLevelModel yy_modelWithJSON:value] : nil;
}




@end
