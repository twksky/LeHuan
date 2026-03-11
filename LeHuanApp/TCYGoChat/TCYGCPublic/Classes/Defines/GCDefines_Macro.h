//
//  GCDefines_Macro.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//
//  全局宏定义

#ifndef GCDefines_Macro_h
#define GCDefines_Macro_h

@class GCModuleService;

#if __has_include(<MWMarsLog/MWMarsLog.h>)
// 使用提供的 MWMarsLog 日志组件
#import <MWMarsLog/MWMarsLog.h>
#define MWLog NSLog
#define GCLogCategory(GCLogCategory, fmt, ...) [MWMarsLog LogCategory:GCLogCategory file:__FILE__ function:__PRETTY_FUNCTION__ line:__LINE__ string:fmt, ##__VA_ARGS__];
#define GCLog(fmt, ...)   [MWMarsLog LogCategory:@"Normal" file:__FILE__ function:__PRETTY_FUNCTION__ line:__LINE__ string:fmt, ##__VA_ARGS__];
#else
// 没有集成 MWMarsLog 时，退化为普通 NSLog，保证工程可编译
#define MWLog NSLog
#define GCLogCategory(GCLogCategory, fmt, ...) NSLog((@"[%@] %s [Line:%d] " fmt), GCLogCategory, __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#define GCLog(fmt, ...)   NSLog((@"[Normal] %s [Line:%d] " fmt), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#endif


//#ifdef DEBUG
////#define GCLog(...)   printf("[Line %d] %s %s\n", __LINE__, __PRETTY_FUNCTION__, [[NSString stringWithFormat:__VA_ARGS__] UTF8String])
////#define GCLog(fmt, ...)   NSLog((@"%s\n" "[Line:%d] \n" fmt), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__);
//
//
//#else
//#define GCLog(...)
//#endif

#define WeakSelf(type) __weak typeof(type) weak##type = type;
#define StrongSelf(type) __strong typeof(type) type = weak##type;


/// 当前服务器时间，毫秒级
#define ServerTimestamp  [GCModuleService serverTimestamp]
/// 获取非空字符串
#define NoneNullString(string)   [string isKindOfClass:NSString.class] ? (string.length ? string : @"") : ([string isKindOfClass:NSNumber.class] ? [NSString stringWithFormat:@"%@", string] : @"")
/// 是否为空对象
#define kObjectIsNil(obj)  (!obj || [obj isKindOfClass:NSNull.class])
/// 字符串是否为空
#define kStringIsEmpty(str) ([str isKindOfClass:NSNull.class] || !str.length ? YES : NO )
/// 数组是否为空
#define kArrayIsEmpty(array) ([array isKindOfClass:NSNull.class] || !array.count)
/// 字典是否为空
#define kDicIsEmpty(dic)  ([dic isKindOfClass:NSNull.class] || !dic.allKeys.count)


#pragma mark - 占位图
/// 图片加载中占位图
#define PlaceholderImage_Default    [UIImage imageWithColor:GCColorFromString(@"FBFBFC")]
/// 图片加载失败占位图
#define PlaceholderImage_Failed     [GCModuleService imageNamed:@"placeholderImage_failed"]
/// 用户头像占位图
#define PlaceholderImage_UserAvatar [GCModuleService imageNamed:@"placeholderImage_avatar"]
///视频审核不通过占位图
#define PlaceholderVideo_Failed  [GCModuleService imageNamed:@"placeholderVideo_failed"]


#pragma mark -- 圆角设置
/// 圆角
#define GCViewRadius(View, Radius)\
\
[View.layer setCornerRadius:(Radius)];\
[View.layer setMasksToBounds:YES]
/// 圆角加边框
#define GCViewBorderRadius(View, Radius, Width, Color)\
\
[View.layer setCornerRadius:(Radius)];\
[View.layer setMasksToBounds:YES];\
[View.layer setBorderWidth:(Width)];\
[View.layer setBorderColor:[Color CGColor]]


#pragma mark -- 颜色定义
///  自定义颜色 字符串
#define GCColorFromString(colorString) [UIColor colorWithHexString:colorString]
///  自定义颜色包含alpha
#define GCColorFromStringA(colorString, alphaValue) [UIColor colorWithHexString:colorString alpha:alphaValue]


// 获取keypath
#define GCKeyPath(obj, keyPath) @(((void)obj.keyPath, #keyPath))

// 数字和字母 正则
#define GCALPHANUM @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

///@用户
#define kATRegular @"@[\\S]+ "  //@"(?<!\\w)@([\\w\\_]+)?"      @"@[\\u4e00-\\u9fa5\\w\\-\\_]+ "  @"@[\\w\\-\\_]+ "    @"\\@(.*?)\\ "


#endif /* GCDefines_Macro_h */
