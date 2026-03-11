//
//  MOCrash.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/26.
//

#import <Foundation/Foundation.h>
#import "MOCrashError.h"


typedef NS_OPTIONS(NSInteger, MOCrashType) {
    /** 开启全部保护*/
    MOCrashTypeAll = 0,
    /** UnrecognizedSelector保护 ，使用到class_addMethod*/
    MOCrashTypeUnrecognizedSelector = 1<<0,
    /** KVO保护*/
    MOCrashTypeKVO = 1<<1,
    /** Notification*/
    MOCrashTypeNotification = 1<<2,
    /** Timer保护*/
    MOCrashTypeTimer = 1<<3,
    /** Containers保护：包括NSArray、NSMutableArray、NSDictionary、NSMutableDictionary、NSString、NSMutableString*/
    MOCrashTypeContainers = 1<<4,
    /** BadAccess(待续)*/
//    MOCrashTypeBadAccess = 1<<5,
    /** 在非主线程中刷新UI（待续）*/
//    MOCrashTypeMainUI = 1<<6,
};


@interface MOCrash : NSObject

/// 开启崩溃保护（支持或运算、自动过滤重复开启的操作）
/// @param crashType 要保护的类型
+ (void)openCrashProtector:(MOCrashType)crashType;


/// 开启崩溃保护（支持或运算并且带错误回调，不支持自动过滤重复操作）
/// @param crashType  保护类型
/// @param errorHandler 错误回调
+ (void)openCrashProtector:(MOCrashType)crashType catchErrorHandler:(void(^_Nullable)(MOCrashError * _Nullable error))errorHandler;


/// 关闭崩溃保护（支持或运算、自动过滤重复关闭或者之前没有开启过防护的操作）
/// @param crashType 要关闭的类型
+ (void)closeCrashProtector:(MOCrashType)crashType;


/// 设置白名单
/// @param ignorePrefixes 要忽略的类的前缀
/// @note 忽略对具有以下指定前缀的类的保护，原因一是减少不必要的操作，二是避免kvo异常发生错误，如一些三方库。 已默认忽略大部分系统类
/// @note 如果想忽略带有百度地图“BMK”前缀的类，那么ignorePrefixes为@[@"BMK"]即可
/// @note 注意：该设置对unrecognizedSelctor错误不起作用。
+ (void)ignoreProtectionsOnClassesWithPrefix:(NSArray *_Nonnull)ignorePrefixes;


/**
 显示debugView，可在任意页面开启
 点击后，会将错误信息显示出来
 */
+ (void)showDebugView;

/**
 隐藏debugView，可在任意页面关闭
 */
+ (void)hideDebugView;

@end

