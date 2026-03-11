//
//  MOCrashTimerExcTarget.m
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import "MOCrashTimerExcTarget.h"
#import "MOCrashError.h"
#import "MOCrashFunctions.h"


MOCrashErrorHandler _Nullable _timerErrorHandler;

@implementation MOCrashTimerExcTarget {
    @package
    NSTimeInterval _ti;
    __weak id _aTarget;
    SEL _aSelector;
    __weak id _userInfo;
    BOOL _yesOrNo;
    NSString *_targetClassName;
}

+ (instancetype)targetWithTimeInterval:(NSTimeInterval)ti target:(id)aTarget selector:(SEL)aSelector userInfo:(id)userInfo repeats:(BOOL)yesOrNo catchErrorHandler:(void(^)(MOCrashError * error))errorHandler{
    return [[self alloc]initWithTimeInterval:ti target:aTarget selector:aSelector userInfo:userInfo repeats:yesOrNo catchErrorHandler:errorHandler];
}

- (instancetype)initWithTimeInterval:(NSTimeInterval)ti target:(id)aTarget selector:(SEL)aSelector userInfo:(id)userInfo repeats:(BOOL)yesOrNo catchErrorHandler:(void(^)(MOCrashError * error))errorHandler{
    if (self = [super init]) {
        _ti = ti;
        _aTarget = aTarget;
        _aSelector = aSelector;
        _userInfo = userInfo;
        _yesOrNo = yesOrNo;
        _targetClassName = NSStringFromClass([aTarget class]);
        _timerErrorHandler = errorHandler;
    }
    return self;
}

- (void)fireProxyTimer:(NSTimer *)timer{
    if (_aTarget) {
        if ([_aTarget respondsToSelector:_aSelector]) {
            MOCrash_SuppressPerformSelectorLeakWarning(
                [_aTarget performSelector:_aSelector withObject:timer];
            );
        }
    }else{
        //报错
        NSArray *callStackSymbolsArr = [NSThread callStackSymbols];
        NSString *errorDes = [NSString stringWithFormat:@"Timer %@ did not invalidate in Class<%@>",timer,_targetClassName];
        MOCrashError *crashError = [MOCrashError errorWithType:MOCrashErrorTypeTimer
                                                         infos:@{MOCrashErrorTimer_Target:_targetClassName == nil?@"":_targetClassName,
                                                                 MOCrashErrorTimer_Reason:errorDes,
                                                                 MOCrashErrorCallStackSymbols:callStackSymbolsArr
                                                                                                   }];
        if (_timerErrorHandler) {
            _timerErrorHandler(crashError);
        }
        [timer invalidate];
        timer = nil;
    }
}

@end
