//
//  GCApi.h
//  GCPublic
//
//  Created by alfie on 2022/1/6.
//
//  网络请求类

#import <MWApi/MWApi.h>
#import "GCDefines_Enum.h"
#import "GCDefines_Macro.h"

typedef void(^GCProgressBlock)(float progress);

extern BOOL Global_4501;

@interface TCYGCApi : MWApi

/// 设置请求OP
- (instancetype)makeReqOp:(GCReqOp)op;

@end




@interface NSObject (GCApi)

/// 构造一个新的API对象，并自动绑定target
- (GCApi *)api; 

@end

