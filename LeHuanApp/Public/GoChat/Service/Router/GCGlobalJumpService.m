//
//  GCGlobalJumpService.m
//  GCPublic
//
//  Created by HuanZheng on 2022/6/8.
//

#import "GCGlobalJumpService.h"


@implementation GCGlobalJumpService

/// 通用跳转
/// @param jumpModel 跳转参数
+ (void)jumpWithModel:(GCGlobalJumpModel *)jumpModel {
    
}

/// 原生页面跳转
/// @param jumpStr 跳转映射字符串
+ (void)jump2NativeVcWithJumpStr:(NSString *)jumpStr {

}


@end


@implementation GCGlobalJumpModel

/// 初始化
- (instancetype)initWithJumpType:(GCGlobalJumpType)jumpType jumpUrl:(NSString *)jumpUrl exParam:(NSDictionary *_Nullable)exParam {
    self = [super init];
    if (self) {
        _jumpType = jumpType;
        _jumpUrl = jumpUrl;
        _exParam = exParam;
    }
    return self;
}

@end
