//
//  GCMomentPhotosCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentPhotosCell_MY7.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import "QX9_GCMomentPhotosCellItem_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCPhotoListView.h"

@interface QX9_GCMomentPhotosCell_MY7 ()
//单张图片显示
@property (nonatomic, strong) UIImageView *singleImageView;
//多张图片显示
@property (nonatomic, strong) GCPhotoListView *multiImageView;
@end

@implementation QX9_GCMomentPhotosCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.bodyView addSubview:self.singleImageView];
        [self.bodyView addSubview:self.multiImageView];
    }
    return self;
}

/// 通过item加载cell
- (void)reloadWithItem:(GCMomentBaseCellItem *)item {
    [super reloadWithItem:item];
    if (![item isKindOfClass:QX9_GCMomentPhotosCellItem_MY7.class]) {
        return;
    }
    QX9_GCMomentPhotosCellItem_MY7 *cItem = (QX9_GCMomentPhotosCellItem_MY7 *)item;
    CGSize bodySize = [cItem photoContentSize];
    if (cItem.isSinglePhoto) {
        self.singleImageView.hidden = NO;
        self.singleImageView.frame = CGRectMake(0, 0, bodySize.width, bodySize.height);
        self.multiImageView.hidden = YES;
        QX9_GCMomentPhotoModel_MY7 *photoModel = cItem.photoList.firstObject;
        [self.singleImageView sd_setImageWithURL:[NSURL URLWithString:photoModel.thumbUrl] placeholderImage:PlaceholderImage_Default];
    } else {
        self.singleImageView.hidden = YES;
        self.multiImageView.hidden = NO;
        self.multiImageView.frame = CGRectMake(0, 0, bodySize.width, bodySize.height);
        [self.multiImageView reloadWithViewModel:cItem.photoListViewModel];
    }

    [self.bodyView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_greaterThanOrEqualTo(bodySize.height);
    }];
}

/// 单张图片点击事件
- (void)imageTapAction {
    QX9_GCMomentPhotosCellItem_MY7 *cItem = (QX9_GCMomentPhotosCellItem_MY7 *)self.item;
    !cItem.photoClickHandler ?: cItem.photoClickHandler(cItem, 0);
}

#pragma mark - GCMomentCellBrowserProtocol
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index {
    QX9_GCMomentPhotosCellItem_MY7 *cItem = (QX9_GCMomentPhotosCellItem_MY7 *)self.item;
    if (cItem.photoList.count == 1) {
        return self.singleImageView;
    }
    return [self.multiImageView getPreViewingRelationViewWithIndex:index];
}

#pragma mark - Getter

- (UIImageView *)singleImageView {
    if (!_singleImageView) {
        _singleImageView = [[UIImageView alloc] init];
        _singleImageView.layer.masksToBounds = YES;
        _singleImageView.layer.cornerRadius = 6.f;
        _singleImageView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(imageTapAction)];
        [_singleImageView addGestureRecognizer:tapGesture];

    }
    return _singleImageView;
}

- (GCPhotoListView *)multiImageView {
    if (!_multiImageView) {
        _multiImageView = [[GCPhotoListView alloc] initWithFrame:CGRectZero config:[GCPhotoListLayoutConfiguration momentConfiguration]];
    }
    return _multiImageView;
}

@end
