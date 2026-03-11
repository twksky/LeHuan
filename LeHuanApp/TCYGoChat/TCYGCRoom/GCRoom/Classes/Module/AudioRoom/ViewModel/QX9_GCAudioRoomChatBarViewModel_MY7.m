//
//  GCAudioRoomChatBarViewModel.m
//  GCRoom
//
//  Created by alfie on 2022/3/30.
//

#import "QX9_GCAudioRoomChatBarViewModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCAudioRoomChatBarViewModel_MY7

#pragma mark - Getter
/// 数据源
- (NSMutableArray<GCAudioRoomChatBarItemModel *> *)items {
    if (!_items) {
        _items = NSMutableArray.array;
    }
    return _items;
}

/// ChatBar高度
- (CGFloat)chatBar_H {
    return SafeArea_H > 0 ? (44 + SafeArea_H) : 54;
}

/// 输入框高度
- (CGFloat)input_H {
    return fmax(49, _input_H);
}

@end


@implementation GCAudioRoomChatBarItemModel

/// 构造方法
+ (instancetype)modelWithType:(GCAudioRoomChatBarItemType)type image:(UIImage *)image selectedImage:(UIImage *)selectedImage {
    
    GCAudioRoomChatBarItemModel *model = GCAudioRoomChatBarItemModel.new;
    model.image = image;
    model.selectedImage = selectedImage;
    model.type = type;
    return model;
}


@end

