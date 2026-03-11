//
//  GCUserRoamModel.m
//  GCPublic
//
//  Created by Apple on 2023/4/25.
//

#import "GCUserRoamModel.h"

@implementation GCUserRoamModel

//是否选择过慢游信息
- (BOOL)hasRoamInfo
{
    if(_city.length > 0 ){
        return YES;
    }
    
    return NO;
}


@end
