//
//  GCBeautyModel.m
//  GCPublic
//
//  Created by alfie on 2022/5/30.
//

#import "TCYGCBeautyModel.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+Disk.h"
#import <FURenderKit/FURenderKit.h>

@implementation TCYGCBeautyModel
 
+ (nullable NSArray<NSString *> *)modelPropertyWhitelist {
    return @[@"beautyEnable", @"skins", @"shapes", @"makeup", @"filter"];
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"skins" : GCBeautyItemModel.class,
        @"shapes" : GCBeautyItemModel.class,
    };
}

#pragma mark - Getter
/// 相芯SDK的美颜参数模型
+ (FUBeauty *)getCurrentBeauty {
    GCBeautyModel *model = MWCache.beauty;
    if (!model.beautyEnable) return nil;
    [model updateData];
    [model resetFuBeauty];
    return model.beauty;
}
/// 获取实时的妆容模型
+ (FUMakeup *)getCurrentMakeup {
    return nil;
}

- (FUBeauty *)beauty {
    if (!_beauty) {
        NSString *path = [[NSBundle mainBundle] pathForResource:@"face_beautification" ofType:@"bundle"];
        _beauty = [[FUBeauty alloc] initWithPath:path name:@"FUBeauty"];
    }
    return _beauty;
}

/// 返回当前选中的美颜数据
- (NSArray<GCBeautyItemModel *> *)selectedItems {
    switch (_selectedSegmentIndex) {
        case GCBeautyTypeShape:
            return self.shapeItems;
        case GCBeautyTypeMakeup:
            return self.makeupItems;
        case GCBeautyTypeFilter:
            return self.filterItems;
        default:
            return self.skinItems;
    }
}

/// 当前选中的美颜ItemIndex
- (NSInteger)selectedItemIndex {
    switch (_selectedSegmentIndex) {
        case GCBeautyTypeShape:
            return self.selectedShapeIndex;
        case GCBeautyTypeMakeup:
            return self.selectedMakeupIndex;
        case GCBeautyTypeFilter:
            return self.selectedFilterIndex;
        default:
            return self.selectedSkinIndex;
    }
}

/// 美肤数据，先初始化为默认数据，再跟服务端数据进行同步
- (NSArray<GCBeautyItemModel *> *)skins {
    if (!_skins) {
        _skins = self.skinItems;
    }
    return _skins;
}

/// 展示用的美肤数据
- (NSArray<GCBeautyItemModel *> *)skinItems {
    if (!_skinItems) {
        _skinItems = self.defaultSkinItems;
        _skinItems.firstObject.isSelected = YES;
    }
    return _skinItems;
}

/// 美型数据，先初始化为默认数据，再跟服务端数据进行同步
- (NSArray<GCBeautyItemModel *> *)shapes {
    if (!_shapes) {
        _shapes = self.shapeItems;
    }
    return _shapes;
}

/// 展示用的美型数据
- (NSArray<GCBeautyItemModel *> *)shapeItems {
    if (!_shapeItems) {
        _shapeItems = self.defaultShapeItems;
        _shapeItems.firstObject.isSelected = YES;
    }
    return _shapeItems;
}

/// 选中的妆容数据
- (GCBeautyItemModel *)makeup {
    if (!_makeup) {
        _makeup = GCBeautyItemModel.new;
        for (GCBeautyItemModel *item in self.makeupItems) {
            if (item.isSelected) {
                _makeup.value = item.value;
                _makeup.type = item.type;
                break;
            }
        }
    }
    return _makeup;
}

/// 本地展示用的妆容数组
- (NSArray<GCBeautyItemModel *> *)makeupItems {
    if (!_makeupItems) {
        _makeupItems = self.defaultMakeupItems;
        _makeupItems.firstObject.isSelected = YES;
    }
    return _makeupItems;
}

/// 选中的滤镜数据
- (GCBeautyItemModel *)filter {
    if (!_filter) {
        _filter = GCBeautyItemModel.new;
        for (GCBeautyItemModel *item in self.filterItems) {
            if (item.isSelected) {
                _filter.value = item.value;
                _filter.type = item.type;
                break;
            }
        }
    }
    return _filter;
}

/// 本地展示用的滤镜数组
- (NSArray<GCBeautyItemModel *> *)filterItems {
    if (!_filterItems) {
        _filterItems = self.defaultFilterItems;
        _filterItems.firstObject.isSelected = YES;
    }
    return _filterItems;
}

/// 是否特殊风格类型（妆容和滤镜，含有无）
- (BOOL)isSpecial {
    return self.selectedSegmentIndex == GCBeautyTypeFilter || self.selectedSegmentIndex == GCBeautyTypeMakeup;
}

#pragma mark - 默认数据
/// 加载默认美肤数据
- (NSArray *)defaultSkinItems {
    return @[
        [GCBeautyItemModel itemWithType:(GCBeautifySkinColorLevel) title:@"美白" icon:@"" value:0.2 ratio:2.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinRedLevel) title:@"红润" icon:@"" value:0.5 ratio:2.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinBlurLevel) title:@"磨皮" icon:@"" value:6.0 ratio:6.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinSharpen) title:@"锐化" icon:@"" value:0.2 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinEyeBright) title:@"亮眼" icon:@"" value:1.0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinToothWhiten) title:@"美牙" icon:@"" value:1.0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinRemovePouchStrength) title:@"去黑眼圈" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:(GCBeautifySkinRemoveNasolabialFoldsStrength) title:@"去法令纹" icon:@"" value:0 ratio:1.0 isBidirection:NO],
    ];
}

/// 加载默认美型数据
- (NSArray *)defaultShapeItems {
    return @[
        [GCBeautyItemModel itemWithType:GCBeautifyShapeEyeEnlarging title:@"大眼" icon:@"" value:0.5 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeCheekThinning title:@"瘦脸" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeCheekV title:@"v脸" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeCheekNarrow title:@"窄脸" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeCheekSmall title:@"小脸" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityNose title:@"瘦鼻" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityForehead title:@"额头" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityMouth title:@"嘴巴" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityChin title:@"下巴" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityPhiltrum title:@"人中" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityLongNose title:@"鼻子长度" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityEyeSpace title:@"眼距" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityEyeRotate title:@"眼睛角度" icon:@"" value:0.5 ratio:1.0 isBidirection:YES],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensitySmile title:@"微笑嘴角" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityCanthus title:@"开眼角" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityCheekbones title:@"瘦颧骨" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeIntensityLowerJaw title:@"瘦下颌骨" icon:@"" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyShapeEyeCircle title:@"圆眼" icon:@"" value:0 ratio:1.0 isBidirection:NO],
    ];
}

/// 构造默认妆容数据
- (NSArray *)defaultMakeupItems {
    return @[
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupOriginal title:@"无" icon:@"beauty_none" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupRabbit title:@"嗲嗲兔" icon:@"beauty_makeup_rabbit" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupFreezingAge title:@"冻龄" icon:@"beauty_makeup_freezingAge" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupGuofeng title:@"国风" icon:@"beauty_makeup_guofeng" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupMixedRace title:@"混血" icon:@"beauty_makeup_mixedRace" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupReductionAge title:@"减龄" icon:@"beauty_makeup_reductionAge" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupWarmWinter title:@"暖冬" icon:@"beauty_makeup_warmWinter" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupGirl title:@"少女" icon:@"beauty_makeup_girl" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupPurpleRhyme title:@"紫韵" icon:@"beauty_makeup_purpleRhyme" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupPaperCranes title:@"千纸鹤" icon:@"beauty_makeup_paperCranes" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupHKStyle title:@"港风" icon:@"beauty_makeup_HKStyle" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupNeighbor title:@"邻家" icon:@"beauty_makeup_neighbor" value:0.7 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyMakeupCharming title:@"妩媚" icon:@"beauty_makeup_charming" value:0.7 ratio:1.0 isBidirection:NO],
    ];
}

/// 构造默认滤镜数据
- (NSArray *)defaultFilterItems {
    return @[
        [GCBeautyItemModel itemWithType:GCBeautifyFilterOriginal title:@"无" icon:@"beauty_none" value:0 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterBailiang1 title:@"白亮" icon:@"白亮" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterNuansediao1 title:@"暖色调" icon:@"暖色调" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterZiran1 title:@"自然1" icon:@"自然1" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterZiran3 title:@"自然2" icon:@"自然3" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterZhiganhui3 title:@"质感灰" icon:@"质感灰" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterMitao3 title:@"蜜桃" icon:@"蜜桃" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterFennen3 title:@"粉嫩" icon:@"粉嫩" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterLengsediao4 title:@"冷色调" icon:@"冷色调" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterGexing1 title:@"个性" icon:@"个性" value:0.4 ratio:1.0 isBidirection:NO],
        [GCBeautyItemModel itemWithType:GCBeautifyFilterXiaoqingxin1 title:@"小清新" icon:@"小清新" value:0.4 ratio:1.0 isBidirection:NO],
    ];
}


#pragma mark - Update
/// 数据变化，重置skins等数据
- (void)resetData {
    self.skins = self.skinItems;
    self.shapes = self.shapeItems;
    self.filter = nil;
    [self filter];
    self.makeup = nil;
}


/// 获取到服务端或本地缓存后，进行更新数据
- (void)updateData {
    // 更新美肤数据
    for (GCBeautyItemModel *item in self.skins) {
        if (item.type < 0 || item.type > 7) {
            NSLog(@"-------------------------- 美型数据错误：%lu --------------------------", (unsigned long)item.type);
            continue;
        }
        GCBeautyItemModel *skinItem = self.skinItems[item.type];
        skinItem.value = item.value;
    }
    // 更新美型数据
    for (GCBeautyItemModel *item in self.shapes) {
        if (item.type < 0 || item.type > 17) {
            NSLog(@"-------------------------- 美肤数据错误：%lu --------------------------", (unsigned long)item.type);
            continue;
        }
        GCBeautyItemModel *shapeItem = self.shapeItems[item.type];
        shapeItem.value = item.value;
    }
    // 更新妆容数据
    {
        GCBeautyItemModel *item = self.makeup;
        if (!item || item.type < 0 || item.type > 12) {
            NSLog(@"-------------------------- 妆容数据错误：%lu --------------------------", (unsigned long)item.type);
        } else {
            self.makeupItems[self.selectedMakeupIndex].isSelected = NO;
            GCBeautyItemModel *makeupItem = self.makeupItems[item.type];
            makeupItem.value = item.value;
            makeupItem.isSelected = YES;
            self.selectedMakeupIndex = item.type;
        }
    }
    // 更新滤镜数据
    {
        GCBeautyItemModel *item = self.filter;
        if (!item || item.type < 0 || item.type > 10) {
            NSLog(@"-------------------------- 滤镜数据错误：%lu --------------------------", (unsigned long)item.type);
        } else {
            self.filterItems[self.selectedFilterIndex].isSelected = NO;
            GCBeautyItemModel *filterItem = self.filterItems[item.type];
            filterItem.value = item.value;
            filterItem.isSelected = YES;
            self.selectedFilterIndex = item.type;
        }
    }
}


#pragma mark - 更新相芯美颜参数
/// 重置相芯美颜参数
- (void)resetFuBeauty {
    // 遍历，更新所有参数
    for (GCBeautyItemModel *item in self.skinItems) {
        [self updateFuSkinItem:item];
    }
    for (GCBeautyItemModel *item in self.shapeItems) {
        [self updateFuShapeItem:item];
    }
    [self updateFuFilterItem:self.filter];
    // 设置美颜SDK参数
    if (self.beautyEnable) {
        [GCRtcModuleService updateBeauty:self.beauty makeup:self.fuMakeup];
    } else {
        [GCRtcModuleService updateBeauty:nil makeup:nil];
    }
}

/// 更新相芯美颜参数
- (void)updateFuBeautyItem:(GCBeautyItemModel *)item {
    switch (self.selectedSegmentIndex) {
        case GCBeautyTypeSkin:
            [self updateFuSkinItem:item];
            break;
        case GCBeautyTypeMakeup:
            [self updateFuMakeupItem:item];
            break;
        case GCBeautyTypeFilter:
            [self updateFuFilterItem:item];
            break;
        case GCBeautyTypeShape:
            [self updateFuShapeItem:item];
            break;
        default:
            [self updateFuShapeItem:item];
            break;
    }
//    [GCRtcModuleService updateBeauty:self.beauty makeup:self.fuMakeup];
}

/// 更新相芯美肤参数
- (void)updateFuSkinItem:(GCBeautyItemModel *)item {
    switch (item.type) {
        case GCBeautifySkinColorLevel:
            self.beauty.colorLevel = item.value;
            break;
        case GCBeautifySkinRedLevel:
            self.beauty.redLevel = item.value;
            break;
        case GCBeautifySkinBlurLevel:
            self.beauty.heavyBlur = 0;
            self.beauty.blurType = 2;
            self.beauty.blurLevel = item.value;
            break;
        case GCBeautifySkinSharpen:
            self.beauty.sharpen = item.value;
            break;
        case GCBeautifySkinEyeBright:
            self.beauty.eyeBright = item.value;
            break;
        case GCBeautifySkinToothWhiten:
            self.beauty.toothWhiten = item.value;
            break;
        case GCBeautifySkinRemovePouchStrength:
            self.beauty.removePouchStrength = item.value;
            break;
        case GCBeautifySkinRemoveNasolabialFoldsStrength:
            self.beauty.removeNasolabialFoldsStrength = item.value;
            break;
        default:
            break;
    }
}

/// 更新相芯美型参数
- (void)updateFuShapeItem:(GCBeautyItemModel *)item {
   // self.beauty.faceShape = 2;
    switch (item.type) {
        case GCBeautifyShapeEyeEnlarging:{
            self.beauty.eyeEnlarging = item.value;
           // [FURenderKit shareRenderKit].beauty.eyeEnlarging = item.value;
        }
            
            break;
        case GCBeautifyShapeCheekThinning:{
            self.beauty.cheekThinning = item.value;
            //[FURenderKit shareRenderKit].beauty.cheekThinning = item.value;
        }
           
            break;
        case GCBeautifyShapeCheekV:{
            self.beauty.cheekV = item.value;
            //[FURenderKit shareRenderKit].beauty.cheekV = item.value;
        }
            
            break;
        case GCBeautifyShapeCheekNarrow:{
            self.beauty.cheekNarrow = item.value;
            //[FURenderKit shareRenderKit].beauty.cheekNarrow = item.value;
        }
            
            break;
        case GCBeautifyShapeCheekSmall:{
            self.beauty.cheekSmall = item.value;
           // [FURenderKit shareRenderKit].beauty.cheekSmall = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityNose:{
            self.beauty.intensityNose = item.value;
            //[FURenderKit shareRenderKit].beauty.intensityNose = item.value;
        }
           
            break;
        case GCBeautifyShapeIntensityForehead:{
            self.beauty.intensityForehead = item.value;
            //[FURenderKit shareRenderKit].beauty.intensityForehead = item.value;
        }
           
            break;
        case GCBeautifyShapeIntensityMouth:{
            self.beauty.intensityMouth = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityMouth = item.value;
        }
           
            break;
        case GCBeautifyShapeIntensityChin:{
            self.beauty.intensityChin = item.value;
            //[FURenderKit shareRenderKit].beauty.intensityChin = item.value;
        }
           
            break;
        case GCBeautifyShapeIntensityPhiltrum:{
            self.beauty.intensityPhiltrum = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityPhiltrum = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityLongNose:{
            self.beauty.intensityLongNose = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityLongNose = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityEyeSpace:{
            self.beauty.intensityEyeSpace = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityEyeSpace = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityEyeRotate:{
            self.beauty.intensityEyeRotate = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityEyeRotate = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensitySmile:{
            self.beauty.intensitySmile = item.value;
            //[FURenderKit shareRenderKit].beauty.intensitySmile = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityCanthus:{
            self.beauty.intensityCanthus = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityCanthus = item.value;
        }
           
            break;
        case GCBeautifyShapeIntensityCheekbones:{
            self.beauty.intensityCheekbones = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityCheekbones = item.value;
        }
            
            break;
        case GCBeautifyShapeIntensityLowerJaw:{
            self.beauty.intensityLowerJaw = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityLowerJaw = item.value;
        }
            
            break;
        case GCBeautifyShapeEyeCircle:
        {
            self.beauty.intensityEyeCircle = item.value;
           // [FURenderKit shareRenderKit].beauty.intensityEyeCircle = item.value;
        }
            
            break;
        default:
            break;
    }
}

/// 更新相芯妆容
- (void)updateFuMakeupItem:(GCBeautyItemModel *)item {
    // 注：嗲嗲兔、冻龄、国风、混血是8.0.0新加的四个组合妆，新组合妆只需要直接加载bundle，不需要绑定到face_makeup.bundle
    if (item.isCombined) {
        // 新组合妆，每次加载必须重新初始化
        self.fuMakeup = [[FUMakeup alloc] initWithPath:item.path name:@"makeup"];
        [GCRtcModuleService updateBeauty:self.beauty makeup:self.fuMakeup];
        // 新组合妆直接设置
        self.fuMakeup.intensity = item.value;
//        self.fuMakeup.filterIntensity = item.value * model.selectedFilterLevel;
    } else {
        self.fuMakeup = [[FUMakeup alloc] initWithPath:[[NSBundle mainBundle] pathForResource:@"face_makeup" ofType:@"bundle"] name:@"makeup"];
        [GCRtcModuleService updateBeauty:self.beauty makeup:self.fuMakeup];
        [self.fuMakeup updateMakeupPackage:[[FUItem alloc] initWithPath:item.path name:item.bundleName] needCleanSubItem:YES];
        // 老组合妆需要遍历所有子妆
        for (GCBeautyMakeupItemModel *singleMakeupModel in item.makeupSubItems) {
            // 计算子妆实际值
            singleMakeupModel.realValue = item.value * singleMakeupModel.value;
            [self updateIntensityOfSingleMakeup:singleMakeupModel];
        }
    }
}

/// 更新子妆容
- (void)updateIntensityOfSingleMakeup:(GCBeautyMakeupItemModel *)singleMakeupModel {
    switch (singleMakeupModel.type) {
        case FUSingleMakeupTypeFoundation:{
            self.fuMakeup.intensityFoundation = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeLip:{
            self.fuMakeup.lipType = singleMakeupModel.lipType;
            self.fuMakeup.isTwoColor = singleMakeupModel.isTwoColorLip;
            self.fuMakeup.intensityLip = singleMakeupModel.realValue;
            if (singleMakeupModel.lipType == FUMakeupLipTypeMoisturizing) {
                // 润泽Ⅱ口红时需要开启口红高光，高光暂时为固定值
                self.fuMakeup.isLipHighlightOn = YES;
                self.fuMakeup.intensityLipHighlight = 0.8;
            } else {
                self.fuMakeup.isLipHighlightOn = NO;
                self.fuMakeup.intensityLipHighlight = 0;
            }
        }
            break;
        case FUSingleMakeupTypeBlusher:{
            self.fuMakeup.intensityBlusher = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeEyebrow:{
            self.fuMakeup.intensityEyebrow = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeEyeshadow:{
            self.fuMakeup.intensityEyeshadow = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeEyeliner:{
            self.fuMakeup.intensityEyeliner = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeEyelash:{
            self.fuMakeup.intensityEyelash = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeHighlight:{
            self.fuMakeup.intensityHighlight = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypeShadow:{
            self.fuMakeup.intensityShadow = singleMakeupModel.realValue;
        }
            break;
        case FUSingleMakeupTypePupil:{
            self.fuMakeup.intensityPupil = singleMakeupModel.realValue;
        }
            break;
    }
}

/// 更新相芯滤镜参数
- (void)updateFuFilterItem:(GCBeautyItemModel *)item {
    self.beauty.filterName = item.filterName;
    self.beauty.filterLevel = item.value;
}

@end


@implementation GCBeautyItemModel

+ (nullable NSArray<NSString *> *)modelPropertyWhitelist {
   return @[@"type", @"value"];
}

+ (instancetype)itemWithType:(NSInteger)type title:(NSString *)title icon:(NSString *)icon value:(float)value ratio:(float)ratio isBidirection:(BOOL)isBidirection {
    GCBeautyItemModel *model = GCBeautyItemModel.new;
    model.title = title;
    model.icon = icon;
    model.type = type;
    model.value = value;
    model.ratio = ratio;
    model.isBidirection = isBidirection;
    return model;
}

/// 返回icon
- (NSString *)icon {
    return _icon.length ? _icon : [NSString stringWithFormat:@"%@-0", self.title];
}

/// 获取滤镜名称
- (NSString *)filterName {
    switch (self.type) {
        case GCBeautifyFilterBailiang1: return FUFilterBaiLiang1;
        case GCBeautifyFilterNuansediao1: return FUFilterNuanSeDiao1;
        case GCBeautifyFilterZiran1: return FUFilterZiRan1;
        case GCBeautifyFilterZiran3: return FUFilterZiRan3;
        case GCBeautifyFilterZhiganhui3: return FUFilterZhiGanHui3;
        case GCBeautifyFilterMitao3: return FUFilterMiTao3;
        case GCBeautifyFilterFennen3: return FUFilterFenNen3;
        case GCBeautifyFilterLengsediao4: return FUFilterLengSeDiao4;
        case GCBeautifyFilterGexing1: return FUFilterGeXing1;
        case GCBeautifyFilterXiaoqingxin1: return FUFilterXiaoQingXin1;
        default: return FUFilterOrigin;
    }
}

/// 是否组合妆容（嗲嗲兔/冻龄/国风/混血）
- (BOOL)isCombined {
    return self.type == GCBeautifyMakeupRabbit || self.type == GCBeautifyMakeupFreezingAge || self.type == GCBeautifyMakeupGuofeng || self.type == GCBeautifyMakeupMixedRace;
}

/// 道具Bundle名称
- (NSString *)bundleName {
    if (!_bundleName) {
        switch (self.type) {
            case GCBeautifyMakeupOriginal: {
                _bundleName = @"xiezhuan";
            }
                break;
            case GCBeautifyMakeupRabbit: {
                _bundleName = @"diadiatu";
            }
                break;
            case GCBeautifyMakeupFreezingAge: {
                _bundleName = @"dongling";
            }
                break;
            case GCBeautifyMakeupGuofeng: {
                _bundleName = @"guofeng";
            }
                break;
            case GCBeautifyMakeupMixedRace: {
                _bundleName = @"hunxie";
            }
                break;
            case GCBeautifyMakeupReductionAge: {
                _bundleName = @"jianling";
            }
                break;
            case GCBeautifyMakeupWarmWinter: {
                _bundleName = @"nuandong";
            }
                break;
            case GCBeautifyMakeupGirl: {
                _bundleName = @"shaonv";
            }
                break;
            case GCBeautifyMakeupPurpleRhyme: {
                _bundleName = @"ziyun";
            }
                break;
            case GCBeautifyMakeupPaperCranes: {
                _bundleName = @"qianzhihe";
            }
                break;
            case GCBeautifyMakeupHKStyle: {
                _bundleName = @"gangfeng";
            }
                break;
            case GCBeautifyMakeupNeighbor: {
                _bundleName = @"linjia";
            }
                break;
            case GCBeautifyMakeupCharming: {
                _bundleName = @"wumei";
            }
                break;
        }
    }
    return _bundleName;
}

/// 道具路径
- (NSString *)path {
    if (!_path) {
        _path = [GCModuleService.assetsBundle pathForResource:self.bundleName ofType:@"bundle"];
    }
    return _path;
}

/// 组合妆数组（包含子妆数据）
- (NSMutableArray<GCBeautyMakeupItemModel *> *)makeupSubItems {
    if (!_makeupSubItems) {
        _makeupSubItems = NSMutableArray.array; 
        // 对应组合妆json文件
        NSString *path = [GCModuleService.assetsBundle pathForResource:self.bundleName ofType:@"json"];
        NSData *data = [[NSData alloc] initWithContentsOfFile:path];
        if (!data.length) return _makeupSubItems;
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
        for (FUSingleMakeupType type = FUSingleMakeupTypeFoundation; type <= FUSingleMakeupTypePupil; type ++) {
            GCBeautyMakeupItemModel *singleMakeupModel = [[GCBeautyMakeupItemModel alloc] init];
            singleMakeupModel.type = type;
            switch (type) {
                case FUSingleMakeupTypeFoundation:{
                    singleMakeupModel.bundleName = dic[@"tex_foundation"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_foundation"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_foundation_color"];
                }
                    break;
                case FUSingleMakeupTypeLip:{
                    singleMakeupModel.value  = [dic[@"makeup_intensity_lip"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_lip_color"];
                    singleMakeupModel.isTwoColorLip = [dic[@"is_two_color"] boolValue];
                    singleMakeupModel.lipType = [dic[@"lip_type"] integerValue];
                }
                    break;
                case FUSingleMakeupTypeBlusher:{
                    singleMakeupModel.bundleName = dic[@"tex_blusher"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_blusher"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_blusher_color"];
                }
                    break;
                case FUSingleMakeupTypeEyebrow:{
                    singleMakeupModel.bundleName = dic[@"tex_brow"];
                    singleMakeupModel.isBrowWarp = [dic[@"brow_warp"] boolValue];
                    singleMakeupModel.browWarpType = [dic[@"brow_warp_type"] integerValue];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_eyeBrow"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_eyeBrow_color"];
                }
                    break;
                case FUSingleMakeupTypeEyeshadow:{
                    // 允许自定义组合妆json文件新加了key：tex_eye_bundle，为了准确判断眼影类型
                    singleMakeupModel.bundleName = dic[@"tex_eye_bundle"] ?: dic[@"tex_eye"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_eye"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_eye_color"];
                }
                    break;
                case FUSingleMakeupTypeEyeliner:{
                    singleMakeupModel.bundleName = dic[@"tex_eyeLiner"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_eyeLiner"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_eyeLiner_color"];
                }
                    break;
                case FUSingleMakeupTypeEyelash:{
                    singleMakeupModel.bundleName = dic[@"tex_eyeLash"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_eyelash"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_eyelash_color"];
                }
                    break;
                case FUSingleMakeupTypeHighlight:{
                    singleMakeupModel.bundleName = dic[@"tex_highlight"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_highlight"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_highlight_color"];
                }
                    break;
                case FUSingleMakeupTypeShadow:{
                    singleMakeupModel.bundleName = dic[@"tex_shadow"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_shadow"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_shadow_color"];
                }
                    break;
                case FUSingleMakeupTypePupil:{
                    singleMakeupModel.bundleName = dic[@"tex_pupil"];
                    singleMakeupModel.value  = [dic[@"makeup_intensity_pupil"] floatValue];
                    singleMakeupModel.colorsArray = dic[@"makeup_pupil_color"];
                }
                    break;
            }
            [_makeupSubItems addObject:singleMakeupModel];
        }
    }
    return _makeupSubItems;
}


@end


@implementation GCBeautyMakeupItemModel

@end

