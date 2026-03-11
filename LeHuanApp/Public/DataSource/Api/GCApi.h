//
//  GCApi.h
//  GCPublic
//
//  Created by apple on 2022/1/6.
//
//  网络请求类

#import <MWApi/MWApi.h>
#import "GCDefines_Enum.h"
#import "GCDefines_Macro.h"

typedef void(^GCProgressBlock)(float progress);

@interface GCApi : MWApi

/// 设置请求OP
- (instancetype)makeReqOp:(GCReqOp)op;

@end


@interface NSObject (GCApi)

/// 构造一个新的API对象，并自动绑定target
- (GCApi *)api; 

@end

