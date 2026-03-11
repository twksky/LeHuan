//
//  MOCrashError.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/26.
//

#import <Foundation/Foundation.h>

FOUNDATION_EXPORT NSString *const MOCrashErrorCallStackSymbols;

/** 发生错误的类或者对象*/
FOUNDATION_EXPORT NSString *const MOCrashErrorUnrecognizedSel_Receiver;
/** 发生错误的方法*/
FOUNDATION_EXPORT NSString *const MOCrashErrorUnrecognizedSel_Func;
/** 发生错误的视图控制器*/
FOUNDATION_EXPORT NSString *const MOCrashErrorUnrecognizedSel_VC;
/** 发生错误的原因简述*/
FOUNDATION_EXPORT NSString *const MOCrashErrorUnrecognizedSel_Reason;


/** 发生KVO重复监听错误的observer*/
FOUNDATION_EXPORT NSString *const MOCrashErrorKVO_Observer;
/** 发生KVO重复监听错误的keypath*/
FOUNDATION_EXPORT NSString *const MOCrashErrorKVO_Keypath;
/** 被重复观察的target*/
FOUNDATION_EXPORT NSString *const MOCrashErrorKVO_Target;
/** 错误原因简述*/
FOUNDATION_EXPORT NSString *const MOCrashErrorKVO_Reason;

/** timer绑定的target*/
FOUNDATION_EXPORT NSString *const MOCrashErrorTimer_Target;
/** timer错误原因简述*/
FOUNDATION_EXPORT NSString *const MOCrashErrorTimer_Reason;

//MARK: Containers错误原因描述
/** 数组越界*/
FOUNDATION_EXPORT NSString *const MOCrashErrorArray_Beyond;
/** 数组insert nil*/
FOUNDATION_EXPORT NSString *const MOCrashErrorArray_NilObject;
/** 字典Nil key*/
FOUNDATION_EXPORT NSString *const MOCrashErrorDictionary_NilKey;
/** 字典 undefinedKey*/
FOUNDATION_EXPORT NSString *const MOCrashErrorDictionary_UndefinedKey;
/** String out of bounds*/
FOUNDATION_EXPORT NSString *const MOCrashErrorString_Beyond;


/** 错误类型*/
typedef NS_ENUM(NSUInteger, MOCrashErrorType) {
    /*UnrecognizedSelector异常*/
    MOCrashErrorTypeUnrecognizedSelector = 1,
    /*KVO异常*/
    MOCrashErrorTypeKVO,
    /*Notification异常*/
    MOCrashErrorTypeNotification,
    /*Timer异常*/
    MOCrashErrorTypeTimer,
    /*Containers*/
    MOCrashErrorTypeContainers
};


@interface MOCrashError : NSObject

/**
 错误类型
 */
@property (nonatomic, assign) MOCrashErrorType errorType;
/**
 错误信息字典，通过相对应的key获取
 */
@property (nonatomic, copy) NSDictionary *errorInfos;
/**
 错误标题
 */
@property (nonatomic, copy) NSString *errorName;
/**
 错误堆栈
 */
@property (nonatomic, copy) NSArray *errorCallStackSymbols;

/**
 初始化方法

 @param errorType 错误类型
 @param errorInfos 错误信息字典
 @return 错误实例
 */
+ (instancetype)errorWithType:(MOCrashErrorType)errorType infos:(NSDictionary *)errorInfos;


@end


