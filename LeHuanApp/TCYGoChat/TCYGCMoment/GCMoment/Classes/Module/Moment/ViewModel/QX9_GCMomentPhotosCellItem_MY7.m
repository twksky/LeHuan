//
//  GCMomentPhotosCellItem.m
//  GCMoment
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentPhotosCellItem_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCPhotoListViewModel.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCMomentBaseCell_MY7.h"

@implementation QX9_GCMomentPhotoModel_MY7

@end

@implementation QX9_GCMomentPhotosCellItem_MY7

/// 返回图片显示区域大小
- (CGSize)photoContentSize {
    CGFloat maxWidth = Screen_W - 99;
    CGFloat height = (Screen_W - 99 - 12) / 3;
    if (self.photoList.count == 1) {
        QX9_GCMomentPhotoModel_MY7 *photoModel = self.photoList.firstObject;
        CGFloat radio = photoModel.width / photoModel.height;
        if (radio > 1) {
            return CGSizeMake(182, 182 / radio);
        } else if (radio < 1) {
            return CGSizeMake(182 * radio, 182);
        } else {
            return CGSizeMake(182, 182);
        }
    } else if (self.photoList.count > 1 && self.photoList.count <= 3) {
        return CGSizeMake(maxWidth, height);
    } else if (self.photoList.count > 3 && self.photoList.count <= 6) {
        return CGSizeMake(maxWidth, 2*height+6);
    } else if (self.photoList.count > 6 && self.photoList.count <= 9) {
        return CGSizeMake(maxWidth, 3*height+12);
    }
    return CGSizeZero;
}

#pragma mark - GCMomentCellBrowserProtocol
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index {
    if ([self.cell conformsToProtocol:@protocol(GCMomentCellBrowserProtocol)]) {
        id<GCMomentCellBrowserProtocol> cell = (id<GCMomentCellBrowserProtocol>)self.cell;
        return [cell getPreViewingRelationViewWithIndex:index];
    }
    return nil;
}

#pragma mark - Getter

- (BOOL)isSinglePhoto {
    return self.photoList.count == 1;
}

- (GCPhotoListViewModel *)photoListViewModel {
    if (!_photoListViewModel) {
        _photoListViewModel = [GCPhotoListViewModel new];
        _photoListViewModel.enableEdit = NO;
        NSMutableArray *array = [NSMutableArray array];
        [self.photoList enumerateObjectsUsingBlock:^(QX9_GCMomentPhotoModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            GCPhotoListCellItem *item = [GCPhotoListCellItem new];
            item.imageUrl = obj.thumbUrl;
            item.cornerRadius = 6.f;
            @weakify(self);
            item.didClickHandler = ^(GCPhotoListCellItem * _Nonnull cItem) {
                @strongify(self);
                !self.photoClickHandler ?: self.photoClickHandler(self, idx);
            };
            [array addObject:item];
        }];
        _photoListViewModel.items = array;
    }
    return _photoListViewModel;
}

@end
