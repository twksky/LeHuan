//
//  GCRoomSettingItemModel.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "QX9_GCRoomSettingItemModel_MY7.h"

@implementation QX9_GCRoomSettingItemModel_MY7

/// 构造方法
+ (instancetype)modelWithType:(GCRoomSettingItemType)type image:(UIImage *)image title:(NSString *)title {
    QX9_GCRoomSettingItemModel_MY7 *model = QX9_GCRoomSettingItemModel_MY7.new;
    model.type = type;
    model.image = image;
    model.title = title;
    return model;
}

@end
