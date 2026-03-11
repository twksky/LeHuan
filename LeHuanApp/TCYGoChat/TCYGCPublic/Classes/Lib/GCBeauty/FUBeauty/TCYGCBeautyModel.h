//
//  GCBeautyModel.h
//  GCPublic
//
//  Created by alfie on 2022/5/30.
//
//  美颜设置模型

#import <Foundation/Foundation.h>
#import <FURenderKit/FUBeauty.h>
#import <FURenderKit/FUMakeup.h>

@class GCBeautyItemModel, GCBeautyMakeupItemModel;

/// 美颜类型
typedef NS_ENUM(NSUInteger, GCBeautyType) {
    GCBeautyTypeSkin   = 0, ///< 美肤
    GCBeautyTypeShape  = 1, ///< 美型
    GCBeautyTypeFilter = 2, ///< 滤镜
    GCBeautyTypeMakeup = 3, ///< 妆容
};

/// 美型类型
typedef NS_ENUM(NSUInteger, GCBeautifyShape) {
    GCBeautifyShapeEyeEnlarging        = 0, ///< "eye_enlarging", 大眼
    GCBeautifyShapeCheekThinning       = 1, ///< "cheek_thinning", 瘦脸
    GCBeautifyShapeCheekV              = 2, ///< "cheek_v", v脸
    GCBeautifyShapeCheekNarrow         = 3, ///< "cheek_narrow", 窄脸
    GCBeautifyShapeCheekSmall          = 4, ///< "cheek_small", 小脸
    GCBeautifyShapeIntensityNose       = 5, ///< "intensity_nose", 瘦鼻
    GCBeautifyShapeIntensityForehead   = 6, ///< "intensity_forehead", 额头
    GCBeautifyShapeIntensityMouth      = 7, ///< "intensity_mouth", 嘴型
    GCBeautifyShapeIntensityChin       = 8, ///< "intensity_chin", 下巴
    GCBeautifyShapeIntensityPhiltrum   = 9, ///< "intensity_philtrum", 缩人中
    GCBeautifyShapeIntensityLongNose   = 10, ///< "intensity_long_nose", 长鼻
    GCBeautifyShapeIntensityEyeSpace   = 11, ///< "intensity_eye_space", 眼距
    GCBeautifyShapeIntensityEyeRotate  = 12, ///< "intensity_eye_rotate", 眼睛角度
    GCBeautifyShapeIntensitySmile      = 13, ///< "intensity_smile", 微笑嘴角
    GCBeautifyShapeIntensityCanthus    = 14, ///< "intensity_canthus", 开眼角
    GCBeautifyShapeIntensityCheekbones = 15, ///< "intensity_cheekbones", 瘦颧骨
    GCBeautifyShapeIntensityLowerJaw   = 16, ///< "intensity_lower_jaw", 瘦下颌骨
    GCBeautifyShapeEyeCircle           = 17, ///< eye_circle 圆眼
};

/// 美肤类型
typedef NS_ENUM(NSUInteger, GCBeautifySkin) {
    GCBeautifySkinColorLevel  = 0, ///< "color_level", 美白
    GCBeautifySkinRedLevel    = 1, ///< "red_level", 红润
    GCBeautifySkinBlurLevel   = 2, ///< "blur_level", 磨皮
    GCBeautifySkinSharpen     = 3, ///< "sharpen", 锐化
    GCBeautifySkinEyeBright   = 4, ///< "eye_bright", 亮眼
    GCBeautifySkinToothWhiten = 5, ///< "tooth_whiten", 美牙
    GCBeautifySkinRemovePouchStrength = 6, ///< "remove_pouch_strength", 去黑眼圈
    GCBeautifySkinRemoveNasolabialFoldsStrength = 7, ///< "remove_nasolabial_folds_strength" 去法令纹
};

/// 滤镜类型
typedef NS_ENUM(NSUInteger, GCBeautifyFilter) {
    GCBeautifyFilterOriginal     = 0, ///< 原始，无滤镜
    GCBeautifyFilterBailiang1    = 1, ///< 白亮1
    GCBeautifyFilterNuansediao1  = 2, ///< 暖色调1
    GCBeautifyFilterZiran1       = 3, ///< 自然1
    GCBeautifyFilterZiran3       = 4, ///< 自然3
    GCBeautifyFilterZhiganhui3   = 5, ///< 质感灰3
    GCBeautifyFilterMitao3       = 6, ///< 蜜桃3
    GCBeautifyFilterFennen3      = 7, ///< 粉嫩3
    GCBeautifyFilterLengsediao4  = 8, ///< 冷色调4
    GCBeautifyFilterGexing1      = 9, ///< 个性1
    GCBeautifyFilterXiaoqingxin1 = 10, ///< 小清新1
};

/// 组合妆容类型
typedef NS_ENUM(NSUInteger, GCBeautifyMakeup) {
    GCBeautifyMakeupOriginal     = 0, ///< 原始，无妆容
    GCBeautifyMakeupRabbit       = 1, ///< 嗲嗲兔
    GCBeautifyMakeupFreezingAge  = 2, ///< 冻龄
    GCBeautifyMakeupGuofeng      = 3, ///< 国风
    GCBeautifyMakeupMixedRace    = 4, ///< 混血
    GCBeautifyMakeupReductionAge = 5, ///< 减龄
    GCBeautifyMakeupWarmWinter   = 6, ///< 暖冬
    GCBeautifyMakeupGirl         = 7, ///< 少女
    GCBeautifyMakeupPurpleRhyme  = 8, ///< 紫韵
    GCBeautifyMakeupPaperCranes  = 9, ///< 千纸鹤
    GCBeautifyMakeupHKStyle      = 10, ///< 港风
    GCBeautifyMakeupNeighbor     = 11, ///< 邻家
    GCBeautifyMakeupCharming     = 12, ///< 妩媚
};


/// 子妆容类型
typedef NS_ENUM(NSUInteger, FUSingleMakeupType) {
    FUSingleMakeupTypeFoundation, ///< 粉底
    FUSingleMakeupTypeLip,        ///< 口红
    FUSingleMakeupTypeBlusher,    ///< 腮红
    FUSingleMakeupTypeEyebrow,    ///< 眉毛
    FUSingleMakeupTypeEyeshadow,  ///< 眼影
    FUSingleMakeupTypeEyeliner,   ///< 眼线
    FUSingleMakeupTypeEyelash,    ///< 睫毛
    FUSingleMakeupTypeHighlight,  ///< 高光
    FUSingleMakeupTypeShadow,     ///< 阴影
    FUSingleMakeupTypePupil       ///< 美瞳
};


#pragma mark - 美颜参数模型
@interface TCYGCBeautyModel : NSObject

/** 美颜开关 */
@property (nonatomic, assign) BOOL   beautyEnable;

/** 美肤数组-服务端/缓存数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *skins;

/** 美型数组-服务端/缓存数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *shapes;

/** 选中妆容-服务端/缓存数据 */
@property (nonatomic, strong) GCBeautyItemModel             *makeup;

/** 选中滤镜-服务端/缓存数据 */
@property (nonatomic, strong) GCBeautyItemModel             *filter;

/** 美肤数组-本地展示数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *skinItems;

/** 美型数组-本地展示数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *shapeItems;

/** 妆容数组-本地展示数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *makeupItems;

/** 滤镜数组-本地展示数据 */
@property (nonatomic, strong) NSArray <GCBeautyItemModel *> *filterItems;

/** 记录当前选中的segmentIndex */
@property (nonatomic, assign) NSInteger selectedSegmentIndex;

/** 记录当前选中的美肤Index */
@property (nonatomic, assign) NSInteger selectedSkinIndex;

/** 记录当前选中的美型Index */
@property (nonatomic, assign) NSInteger selectedShapeIndex;

/** 记录当前选中的妆容Index */
@property (nonatomic, assign) NSInteger selectedMakeupIndex;

/** 记录当前选中的滤镜Index */
@property (nonatomic, assign) NSInteger selectedFilterIndex;

/** 相芯SDK的美颜参数模型 */
@property (nonatomic, strong) FUBeauty   *beauty;

/** 相芯SDK的妆容模型 */
@property (nonatomic, strong) FUMakeup   *fuMakeup;

/// 获取实时的美颜模型
+ (FUBeauty *)getCurrentBeauty;

/// 获取实时的妆容模型
+ (FUMakeup *)getCurrentMakeup;

/// 是否特殊风格类型（妆容和滤镜，含有"无"Item）
- (BOOL)isSpecial;

/// 当前选中的美颜数组
- (NSArray <GCBeautyItemModel *> *)selectedItems;

/// 当前选中的美颜ItemIndex
- (NSInteger)selectedItemIndex;

/// 获取到服务端或本地缓存后，进行更新数据
- (void)updateData;

/// 数据变化，重置skins等数据
- (void)resetData;

/// 重置相芯美颜参数
- (void)resetFuBeauty;

/// 更新相芯美颜参数
- (void)updateFuBeautyItem:(GCBeautyItemModel *)item;

/// 更新相芯美肤参数
- (void)updateFuSkinItem:(GCBeautyItemModel *)item;

/// 更新相芯美型参数
- (void)updateFuShapeItem:(GCBeautyItemModel *)item;

/// 更新相芯妆容
- (void)updateFuMakeupItem:(GCBeautyItemModel *)item;

/// 更新相芯滤镜参数
- (void)updateFuFilterItem:(GCBeautyItemModel *)item;

@end


#pragma mark - 美颜子参数模型
@interface GCBeautyItemModel : NSObject

/** 美颜(美型/美肤/妆容/滤镜)子类型 */
@property (nonatomic, assign) NSInteger  type;

/** 标题描述 */
@property (nonatomic, copy) NSString     *title;

/** icon */
@property (nonatomic, copy) NSString     *icon;

/** 当前的值 */
@property (nonatomic, assign) float      value;

/** 换算比例，slider的value为0-1，需要进行换算 */
@property (nonatomic, assign) float      ratio;

/** 是否选中 */
@property (nonatomic, assign) BOOL       isSelected;

/** 是否双向滑动（额头/嘴巴/下巴/人中/鼻子长度/眼距/眼睛角度） */
@property (nonatomic, assign) BOOL       isBidirection;

/** 道具Bundle名称 */
@property (nonatomic, copy) NSString     *bundleName;

/** 道具路径 */
@property (nonatomic, copy) NSString     *path;

/** 组合妆数组（包含子妆数据）*/
@property (nonatomic, strong) NSMutableArray <GCBeautyMakeupItemModel *> *makeupSubItems;

/// 获取滤镜名称
- (NSString *)filterName;

/// 是否组合妆容（嗲嗲兔/冻龄/国风/混血）
- (BOOL)isCombined;

/// 构造方法
+ (instancetype)itemWithType:(NSInteger)type title:(NSString *)title icon:(NSString *)icon value:(float)value ratio:(float)ratio isBidirection:(BOOL)isBidirection;

@end


#pragma mark - 美颜-妆容子参数模型
@interface GCBeautyMakeupItemModel : NSObject

/// 妆容类型
@property (nonatomic, assign) FUSingleMakeupType  type;
/// 加载到子妆的图片或者bundle
@property (nonatomic, copy) NSString *bundleName;
/// 妆容程度值
@property (nonatomic, assign) float value;
/// 实际妆容程度值（子妆value * 组合妆value）
@property (nonatomic, assign) float realValue;
/// 妆容颜色
@property (nonatomic, copy) NSArray *colorsArray;
/// 是否双色口红
@property (nonatomic, assign) BOOL isTwoColorLip;
/// 口红类型
@property (nonatomic, assign) NSInteger lipType;
/// icon
@property (nonatomic, copy) NSString *icon;
/// 标题
@property (nonatomic, copy) NSString *title;
/// 是否使用眉毛变形
@property (nonatomic, assign) BOOL isBrowWarp;
/// 眉毛类型（0柳叶眉  1上挑眉  2一字眉  3英气眉  4远山眉  5标准眉  6扶形眉  7剑眉  8日常风  9日系风）
@property (nonatomic, assign) NSInteger browWarpType;
/// 子妆可选颜色数组
@property (nonatomic, copy) NSArray<NSArray *> *colors;
/// 默认选择颜色索引
@property (nonatomic, assign) NSInteger defaultColorIndex;


@end
