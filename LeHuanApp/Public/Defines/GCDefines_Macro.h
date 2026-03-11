//
//  GCDefines_Macro.h
//  Pods
//
//  Created by apple on 2022/1/6.
//
//  全局宏定义

#ifndef GCDefines_Macro_h
#define GCDefines_Macro_h

#define WeakSelf(type) __weak typeof(type) weak##type = type;
#define StrongSelf(type) __strong typeof(type) type = weak##type;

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
#define PlaceholderImage_Default    [UIImage imageWithColor:Color(@"FBFBFC")]
/// 图片加载失败占位图
#define PlaceholderImage_Failed     [UIImage imageNamed:@"placeholderImage_failed"]
/// 用户头像占位图
#define PlaceholderImage_UserAvatar [UIImage imageNamed:@"placeholderImage_avatar"]
///视频审核不通过占位图
#define PlaceholderVideo_Failed  [UIImage imageNamed:@"placeholderVideo_failed"]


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

// 获取keypath
#define GCKeyPath(obj, keyPath) @(((void)obj.keyPath, #keyPath))

// 数字和字母 正则
#define GCALPHANUM @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"

///@用户
#define kATRegular @"@[\\S]+ "  //@"(?<!\\w)@([\\w\\_]+)?"      @"@[\\u4e00-\\u9fa5\\w\\-\\_]+ "  @"@[\\w\\-\\_]+ "    @"\\@(.*?)\\ "

#endif /* GCDefines_Macro_h */
