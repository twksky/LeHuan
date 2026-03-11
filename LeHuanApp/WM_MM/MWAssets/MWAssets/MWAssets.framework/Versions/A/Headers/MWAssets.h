//
//  MWAssets.h
//  MWAssets
//
//  Created by alfie on 2020/12/2.
//
//  加载资源的工具类
//  V1.3.7
//  新增多语言的镜像布局适配
//  修复镜像问题的bug，兼容系统控制器镜像，系统特殊控件镜像
//  镜像文本对齐问题，新增对齐镜像控制

#import <Foundation/Foundation.h>
#import "NSObject+MWAssets.h"
#import "NSString+Localizable.h"
#import "UIView+MWAssets.h"

/// 布局方式
typedef NS_ENUM(NSInteger, MWSemanticContentAttribute) {
    MWSemanticContentAttributeNone = 0, ///< 默认，不处理多语言镜像
    MWSemanticContentAttributeForceLeftToRight = 1, ///< 强制从左到右
    MWSemanticContentAttributeForceRightToLeft = 2, ///< 强制从右到左，MWAssets会自动做镜像处理
};

#pragma mark - 国际化语言宏定义
///< 获取当前语言的国际化字符串
#define MWLocalizedString(key) key.localizable

///< 获取指定语言的国际化字符串
#define MWLocalizedStringForLanguage(key, language) [key localizableForLanguage:language]

///< 国际化兼容：判断两个字符串是否相同（任意一种语言相同都会返回true）
#define MWLocalizedIsEqualToString(string1, string2) [string1 mw_isEqualToString:string2]

///< 国际化兼容：判断字符串1是否包含字符串2（任意一种语言包含都会返回true）
#define MWLocalizedContainsString(string1, string2) [string1 mw_containsString:string2]

///< 国际化兼容：字符串1中查找字符串2，如果包含会返回对应Range
#define MWLocalizedRangeOfString(string, searchString) [string mw_rangeOfString:searchString]

///< 国际化兼容：将字符串string的target替换为replacement（任意一种语言包含都会返回true）
#define MWLocalizedReplacingString(string, target, replacement) [string mw_stringByReplacingOccurrencesOfString:target withString:replacement]


#pragma mark - 语言定义
typedef NSString *MWLanguage NS_STRING_ENUM;
static MWLanguage MWLanguageChinese = @"zh"; ///< 简体中文
static MWLanguage MWLanguageChineseTraditional = @"zh-Hant"; ///< 繁体中文-中国台湾
static MWLanguage MWLanguageChineseHongKong = @"zh-Hant-HK"; ///< 繁体中文-中国香港
static MWLanguage MWLanguageEnglish = @"en"; ///< 英文
static MWLanguage MWLanguageKorean = @"ko"; ///< 韩文
static MWLanguage MWLanguageRussian = @"ru"; ///< 俄语
static MWLanguage MWLanguageGerman = @"de"; ///< 德语
static MWLanguage MWLanguageArabic = @"ar"; ///< 阿拉伯语
static MWLanguage MWLanguageUkrainian = @"uk"; ///< 乌克兰语


@protocol MWAssetsLanguageDelegate <NSObject>
@optional;

/// 自定义多语言的bundle路径，默认在mainBundle下自动根据语言查找对应strings文件
+ (NSBundle *)bundleForLanguage:(MWLanguage)language;

/// 自定义扩展多语言的字符串包，如果MWAssets在bundle找不到key时，会从扩展中继续查询
+ (NSString *)localizedStringExtensionForKey:(NSString *)key language:(MWLanguage)language;

/// 如果项目中存在自定义的文本输入框类型（如：YYLable，YYTextView），在这个扩展方法中返回改类型，MWAssets会自动兼容多语言的镜像处理
+ (NSArray <Class> *)extensionTextClassesForMirror;

@end


@interface MWAssets : NSObject

/// 多语言代理
@property (class) Class <MWAssetsLanguageDelegate> languageDelegate;

/// 设置/获取 App支持的语言，默认为所有语言
@property (class, copy) NSArray <MWLanguage> *allLanguages;

/*!
 * @brief 设置/获取 App基础语言
 *
 * @discussion
 * 如果未设置 mainLanguage
 * - 如果未设置过 allLanguages，则默认基础语言为系统语言
 * - 如果已设置过 allLanguages，则返回allLanguages里的第一个语言作为基础语言
 *
 * 如果已设置 mainLanguage
 * - 如果 allLanguages 不包含 mainLanguage，则 mainLanguage 设置无效，会返回allLanguages里的第一个语言作为基础语言
 */
@property (class) MWLanguage mainLanguage;

/*!
 * @brief 设置/获取 当前语言
 *
 * @discussion
 * 如果未设置过 language，直接返回基础语言作为当前语言；
 * 如果已设置过 language，
 * - 如果 allLanguages 不包含 language，则 language 设置无效，直接返回基础语言作为当前语言；
 */
@property (class) MWLanguage language;

/*!
 * @brief 设置当前语言是否跟随手机系统，默认false
 *
 * @discussion
 * true：跟随系统，如果系统语言为不支持的语言，则当前语言会设置为基础语言
 * false：不跟随系统
 */
@property (class) BOOL followSystemLanguage;

/*!
 * @brief 设置文本自动国际化开关
 *
 * @discussion
 * true：打开开关，每次UILabel等文本控件在设置文本时，都会自动对text进行国际化后再展示
 * false：关闭开关，则不会自动国际化
 */
@property (class) BOOL localizedTextEnable;

/*!
 * @brief 设置布局方式
 */
@property (class) MWSemanticContentAttribute semanticContentAttribute;

/// 获取镜像处理的文本类
+ (NSArray <Class> *)textClassesForMirror;

/// 输入日志：当前语言相关信息
+ (void)logLanguageInfo;

/// 获取当前语言的文件bundle
+ (NSBundle *)languageBundle;

/// 获取指定语言文件的bundle
+ (NSBundle *)bundleForLanguage:(MWLanguage)language;

/*!
 * @brief 获取组件的 NSBundle资源
 *
 * @param bundleName    组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 * @param aClass        组件中的任意一个类的类名
 * @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (NSBundle *)bundleWithName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件的 文件资源的path
 *
 * @param assetsName    文件的名称，带上后缀
 * @param bundleName    组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 * @param aClass        组件中的任意一个类的类名
 * @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (NSString *)pathWithAssetsName:(NSString *)assetsName bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件的 UINib资源
 *
 * @param nibName       nib的名称
 * @param bundleName    组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 * @param aClass        组件中的任意一个类的类名
 * @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (UINib *)nibWithName:(NSString *)nibName bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件Xib的 UIView资源
 *
 * @param name          UIView的名称
 * @param bundleName    组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 * @param aClass        组件中的任意一个类的类名
 * @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (NSArray <__kindof UIView *> *)xibViewWithName:(NSString *)name bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件Xib的 UIViewController资源
 *
 * @param name          ViewController的名称
 * @param bundleName    组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 * @param aClass        组件中的任意一个类的类名
 * @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (UIViewController *)xibViewControllerWithName:(NSString *)name bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件的 图片资源
 *
 *  @param imageName     图片名称，不需要写后缀，也不需要写@2x @3x
 *  @param bundleName    图片所在组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 *  @param aClass        图片所在组件的任意一个类的类名
 *  @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (UIImage *)imageWithNamed:(NSString *)imageName bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;

/*!
 * @brief 获取组件的 字体资源
 *
 *  @param fontName      字体名称 eg. gilroy-bold.otf
 *  @param fontSize      字体大小
 *  @param bundleName    字体所在组件的bundle的名称，一般跟组件名一样，如果组件中没有使用子Bundle来存放资源，bundleName传nil
 *  @param aClass        字体所在组件的任意一个类的类名
 *  @param useFrameworks 组件的Podfile是否使用了use_frameworks!，这里建议组件不使用use_frameworks!
 */
+ (UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize bundleName:(NSString *)bundleName aClass:(Class)aClass useFrameworks:(BOOL)useFrameworks;


@end




