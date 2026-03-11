//
//  MOCrashError.m
//  MOCrash
//
//  Created by MOiMac on 2021/7/26.
//

#import "MOCrashError.h"

NSString *const MOCrashErrorCallStackSymbols = @"ErrorCallStackSymbols";

NSString *const MOCrashErrorUnrecognizedSel_Receiver = @"ErrorObject";
NSString *const MOCrashErrorUnrecognizedSel_Func = @"ErrorSelector";
NSString *const MOCrashErrorUnrecognizedSel_VC = @"ErrorViewController";
NSString *const MOCrashErrorUnrecognizedSel_Reason = @"ErrorReason";

NSString *const MOCrashErrorKVO_Observer = @"ErrorObserver";
NSString *const MOCrashErrorKVO_Keypath = @"ErrorKeypath";
NSString *const MOCrashErrorKVO_Target = @"ErrorKeypathFrom";
NSString *const MOCrashErrorKVO_Reason = @"ErrorReason";

NSString *const MOCrashErrorTimer_Target = @"ErrorTarget";
NSString *const MOCrashErrorTimer_Reason = @"ErrorReason";


NSString *const MOCrashErrorArray_Beyond = @"ArrayBeyondBounds";
NSString *const MOCrashErrorArray_NilObject = @"ArrayInsertNil";

NSString *const MOCrashErrorDictionary_NilKey = @"DictionaryNilKey";
NSString *const MOCrashErrorDictionary_UndefinedKey = @"DictionaryUndefinedKey";

NSString *const MOCrashErrorString_Beyond = @"StringOutOfBounds";


@implementation MOCrashError

+ (instancetype)errorWithType:(MOCrashErrorType)errorType infos:(NSDictionary *)errorInfos {
    return [[self alloc] initWithType:errorType infos:errorInfos];
}

- (instancetype)initWithType:(MOCrashErrorType)errorType infos:(NSDictionary *)errorInfos{
    if (self = [super init]) {
        self.errorType = errorType;
        self.errorInfos = errorInfos;
    }
    return self;
}

- (NSString *)errorName{
    if (!_errorName) {
        _errorName = @"MOCrash拦截到的错误";
    }
    return _errorName;
}

- (NSArray *)errorCallStackSymbols{
    if (!_errorCallStackSymbols) {
        if ([self.errorInfos.allKeys containsObject:MOCrashErrorCallStackSymbols]) {
            _errorCallStackSymbols = [self.errorInfos objectForKey:MOCrashErrorCallStackSymbols];
        }else{
            _errorCallStackSymbols = @[];
        }
    }
    return _errorCallStackSymbols;
}


@end
