//
//  GCGiftVapOperation.m
//  GCPublic
//
//  Created by xqh on 2022/2/24.
//

#import "QX9_GCGiftVapOperation_MY7.h"

#import <KVOController/KVOController.h>



@implementation QX9_GCGiftVapOperation_MY7

@synthesize finished = _finished;
@synthesize executing = _executing;


- (instancetype)init
{
    self = [super init];
    if (self) {
        _finished = NO;
        _executing = NO;
    }
    return self;
}


+ (instancetype)addOperationWithGCGiftVapModel:(QX9_GCGiftVapModel_MY7 *)model complete:(void (^)(QX9_GCGiftVapModel_MY7 *))complete {
    QX9_GCGiftVapOperation_MY7 *op = [[QX9_GCGiftVapOperation_MY7 alloc] init];
    op.action = complete;
    op.model = model;
    return op;
}

- (void)start {
    if (self.isCancelled) {
        _finished = YES;
        return;
    }
    _executing = YES;
    if (self.action) self.action(self.model);

    
    [self.KVOController unobserve:self.model keyPath:@"playStatus"];
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:self.model keyPath:@"playStatus" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCGiftVapModel_MY7 *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
//        NSLog(@"[vap  change = %ld",object.playStatus);
        if(object.playStatus == GCGiftDisplayPlayStatus_Finish) {
            weakSelf.finished = YES;
        }
    }];
    
}

#pragma mark -  手动触发 KVO 设置操作开始结束
- (void)setExecuting:(BOOL)executing
{
    [self willChangeValueForKey:@"isExecuting"];
    _executing = executing;
    [self didChangeValueForKey:@"isExecuting"];
}

- (void)setFinished:(BOOL)finished
{
    [self willChangeValueForKey:@"isFinished"];
    _finished = finished;
    [self didChangeValueForKey:@"isFinished"];
}

@end
