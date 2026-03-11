//
//  GCGiftVapOperation.h
//  GCPublic
//
//  Created by xqh on 2022/2/24.
//

#import <Foundation/Foundation.h>
#import "GCGiftVapView.h"


@interface QX9_GCGiftVapOperation_MY7 : NSOperation

@property (nonatomic, strong) QX9_GCGiftVapModel_MY7 *model;
@property (nonatomic, copy) void (^action)(QX9_GCGiftVapModel_MY7 *vapModel);

+ (instancetype)addOperationWithGCGiftVapModel:(QX9_GCGiftVapModel_MY7 *)model complete:(void(^)(QX9_GCGiftVapModel_MY7 *vapModel))complete;

@end

