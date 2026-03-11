//
//  GCDefines_UI.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//
//  UI 定义文件

#ifndef GCDefines_UI_h
#define GCDefines_UI_h

#import "GCModuleService.h" ///注意互相引用

#pragma mark - 字体定义
/// 系统字体
#define GCFont(font)              [UIFont systemFontOfSize:font]
#define GCFont_Scale(font)        [UIFont systemFontOfSize:font*GCScale]
#define GCFont_Bold(font)         [UIFont boldSystemFontOfSize:font]
#define GCFont_BoldScale(font)    [UIFont boldSystemFontOfSize:font*GCScale]
/// 其他字体
#define GCFont_Semibold(font)     [UIFont fontWithName:@"PingFangSC-Semibold" size:font]
#define GCFont_Regular(font)      [UIFont fontWithName:@"PingFangSC-Regular" size:font]
#define GCFont_Medium(font)       [UIFont fontWithName:@"PingFangSC-Medium" size:font]
#define GCFont_SFMedium(font)     [UIFont fontWithName:@"SFMono-Medium" size:font]
/// 纯数组、英文使用  Gilroy-Bold对应文件（gilroy-bold-4.otf）
#define GCFont_GilroyBold(font)            [GCModuleService fontWithName:@"gilroy-bold-4.otf" size:font]
#define GCFont_GilroyMedium(font)          [GCModuleService fontWithName:@"gilroy-Medium.otf" size:font]
#define GCFont_GilroyRegular(font)         [GCModuleService fontWithName:@"gilroy-regular.otf" size:font]
#define GCFont_GilroyExtraBoldItalic(font) [GCModuleService fontWithName:@"gilroy-ExtraBoldItalic.otf" size:font]


#pragma mark - 布局宽高定义
/// 屏幕宽度
#define Screen_W            (UIScreen.mainScreen.bounds.size.width)
/// 屏幕高度
#define Screen_H            (UIScreen.mainScreen.bounds.size.height)
/// 状态栏高度
#define StatusBar_H         (UIApplication.sharedApplication.statusBarFrame.size.height)
/// 导航栏高度（包含状态栏）
#define NaviBar_H           (StatusBar_H + 44.f)
/// 导航栏高度（不包含状态栏）
#define NaviBarContent_H    (44.0f)
/// TabBar高度
#define TabBar_H            ((StatusBar_H == 20) ? 49.f : 83.f)
/// 底部安全区高度
#define SafeArea_H          ((StatusBar_H == 20) ? 0.f : 34.f)
/// 底部自定义BottomBar高度
#define BottomBar_H         ((StatusBar_H == 20) ? 49.f : 64.f)


#pragma mark - 数值定义
/// 当前屏幕与6的比例
#define GCScale  (Screen_W / 375.0)
/// 按屏幕比例获取大小
#define GCScaleFloat(float) (GCScale*(float))
/// 如果屏幕比例(GCScale) > 1，则按比例获取大小，如果 < 1，则直接按1倍获取
#define GCGreaterScaleFloat(float) (GCScale > 1 ? GCScale*(float) : float)
/// 如果屏幕比例(GCScale) < 1，则按比例获取大小，如果 > 1，则直接按1倍获取
#define GCLessScaleFloat(float) (GCScale < 1 ? GCScale*(float) : float)
/// 遮罩阴影的透明度
#define ShadowAlpha         (0.4)
/// 大圆角
#define CornerRadius_Large  (16)
/// 中圆角
#define CornerRadius_Medium (8)
/// 小圆角
#define CornerRadius_Small  (4)

#define kAppBannerHeight  90

#define kiPhone6_W 375
#define kiPhone6_H 667

#pragma mark - 颜色定义
/*!
 * @note 1.如果是有适配暗黑模式的颜色，统一使用GCColor开头
 * @note 2.如果只需要取暗黑模式中的深色，统一使用GCDarkColor开头
 * @note 3.如果只需要取暗黑模式中的浅色，统一使用GCLightColor开头
 * @note 4.考虑到后期可能要兼容暗黑模式，以下定义的颜色默认都是GCColor开头
 * @note 5.同一主题的颜色如果有好几种，结尾用数字1234...标记，代表从深到浅，比如字体色GCColor_Text1, GCColor_Text2, GCColor_Text3
 * @note 6.颜色的声明如果使用RGBA的方式构造，需要添加16进制的色值的注释
 */
/// APP 主色 #F53A67 主题色
//#define GCColor_Main               [UIColor colorWithRed:(245)/255.0 green:(58)/255.0 blue:(103)/255.0 alpha:(1)]
#define GCColor_Main               [UIColor colorWithHexString:@"#977AF4"]
/// APP 主色 不可选中状态
#define GCColor_Main_Disable       [GCColor_Main colorWithAlphaComponent:0.1]
/// APP 主色渐变色结束色值，未确认
#define GCColor_Main_GradientEnd   [UIColor colorWithHexString:@"#FF8AF5"]



///< 字体色1 #2F2F31
#define GCColor_Text1              [UIColor colorWithRed:(47)/255.0 green:(47)/255.0 blue:(49)/255.0 alpha:(1)]
/// 字体色2 #3D4049
#define GCColor_Text2              [UIColor colorWithRed:(61)/255.0 green:(64)/255.0 blue:(73)/255.0 alpha:(1)]
/// 字体色3 #6D6F76
#define GCColor_Text3              [UIColor colorWithRed:(109)/255.0 green:(111)/255.0 blue:(118)/255.0 alpha:(1)]
/// 字体色4 #B6B7BA
#define GCColor_Text4              [UIColor colorWithRed:(182)/255.0 green:(183)/255.0 blue:(186)/255.0 alpha:(1)]
/// 字体色5 #DBDBDD
#define GCColor_Text5              [UIColor colorWithRed:(219)/255.0 green:(219)/255.0 blue:(221)/255.0 alpha:(1)]
// 字体色6 #EEEEEF
#define GCColor_Text6              [UIColor colorWithRed:(182)/255.0 green:(183)/255.0 blue:(186)/255.0 alpha:(1)]
// 字体色6.5 #F3F3F5
#define GCColor_Text6_5            [UIColor colorWithHexString:@"#F3F3F5"]
/// 字体色7 #F7F7F8
#define GCColor_Text7              [UIColor colorWithRed:(247)/255.0 green:(247)/255.0 blue:(248)/255.0 alpha:(1)]
/// 字体色8 #FBFBFC
#define GCColor_Text8              [UIColor colorWithHexString:@"#FBFBFC"]
/// 基础背景颜色 #F7F7F8
#define GCColor_Background         GCColor_Text7
/// 分割线颜色 #EEEEEF
#define GCColor_Line               [UIColor colorWithRed:(238)/255.0 green:(238)/255.0 blue:(239)/255.0 alpha:(1)]
/// cell分割线 #0C101B
#define GCColor_Cell_Line          [UIColor colorWithRed:(12)/255.0 green:(16)/255.0 blue:(27)/255.0 alpha:(0.05)]
/// 边框色 
#define GCColor_Border             [UIColor colorWithHexString:@"#c4c4c4"]
/// 阴影色
#define GCColor_Shadow             [UIColor colorWithRed:(240)/255.0 green:(240)/255.0 blue:(240)/255.0 alpha:(1)]
/// 提醒色
#define GCColor_Tip                [UIColor colorWithRed:(173)/255.0 green:(173)/255.0 blue:(173)/255.0 alpha:(1)]

/// 黄色 #FFDF6F
#define GCColor_Yellow             [UIColor colorWithRed:(255)/255.0 green:(223)/255.0 blue:(111)/255.0 alpha:(1)]
/// 紫色 #7B3AF6
#define GCColor_Purple             [UIColor colorWithRed:(123)/255.0 green:(58)/255.0 blue:(246)/255.0 alpha:(1)]
/// 深紫色 #B14EFF
#define GCColor_DarkPurple         [UIColor colorWithRed:(177)/255.0 green:(78)/255.0 blue:(255)/255.0 alpha:(1)]
/// 淡粉色 #FFB5EA
#define GCColor_LightPink          [UIColor colorWithRed:(255)/255.0 green:(181)/255.0 blue:(234)/255.0 alpha:(1)]
/// 绿色 #56DA8B
#define GCColor_Green              [UIColor colorWithRed:(86)/255.0 green:(218)/255.0 blue:(139)/255.0 alpha:(1)]
/// 蓝色 #6D70E4
#define GCColor_Blue               [UIColor colorWithRed:(109)/255.0 green:(112)/255.0 blue:(228)/255.0 alpha:(1)]
/// 淡蓝色 #8297B7
#define GCColor_LightBlue          [UIColor colorWithRed:(130)/255.0 green:(151)/255.0 blue:(183)/255.0 alpha:(1)]
/// 棕色 #8F552A
#define GCColor_Brown              [UIColor colorWithRed:(143)/255.0 green:(85)/255.0 blue:(42)/255.0 alpha:(1)]
/// 淡棕色 #8A6A57
#define GCColor_LightBrown         [UIColor colorWithRed:(138)/255.0 green:(106)/255.0 blue:(87)/255.0 alpha:(1)]
/// 红色 #F53A67
#define GCColor_Red                [UIColor colorWithHexString:@"#F53A67"]
/// 按钮不可用 红色 #F53A67 0.3
#define GCColor_Red_Disable        [GCColor_Main colorWithAlphaComponent:0.3]
/// 白色 #FFFFFF
#define GCColor_White              [UIColor colorWithRed:(255.0)/255.0 green:(255.0)/255.0 blue:(255.0)/255.0 alpha:(1)]
#endif /* GCDefines_UI_h */
