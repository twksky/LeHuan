//
//  GCPhotoListViewCell.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//

#import "TCYGCPhotoListViewCell.h"
#import <GCPublic/GCPublic.h>
#import <SDWebImage/UIImageView+WebCache.h>
#import "TCYGCPhotoListViewModel.h"
#import <GCPublic/GCMomentModuleService.h>

@interface TCYGCPhotoListViewCell ()
@property (nonatomic, strong) UIImageView *imageView;
@property (nonatomic, strong) UIButton *deleteBtn;
@end

@implementation TCYGCPhotoListViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.imageView];
        [self.contentView addSubview:self.deleteBtn];
        [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        [self.deleteBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.right.top.mas_equalTo(0);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 通过item刷新cell
- (void)reloadCellWithItem:(GCPhotoListCellItem *)item {
    _item = item;
    if (item.localImage) {
        self.imageView.image = item.localImage;
    } else if (item.imageUrl.length) {
        [self.imageView sd_setImageWithURL:[NSURL URLWithString:item.imageUrl] placeholderImage:PlaceholderImage_Default];
    }
    self.imageView.layer.cornerRadius = item.cornerRadius;
    self.deleteBtn.hidden = !item.isEditing;
}

/// 删除事件
- (void)deleteAction {
    !self.item.deleteClickHandler ?: self.item.deleteClickHandler(self.item);
}

/// 点击事件
- (void)tapAction {
    !self.item.didClickHandler ?: self.item.didClickHandler(self.item);
}

#pragma mark - Getter

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.layer.masksToBounds = YES;
        _imageView.userInteractionEnabled = YES;
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _imageView;
}

- (UIButton *)deleteBtn {
    if (!_deleteBtn) {
        _deleteBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_deleteBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_photo_delete"] forState:UIControlStateNormal];
        [_deleteBtn setImageEdgeInsets:UIEdgeInsetsMake(0, 14, 14, 0)];
        [_deleteBtn addTarget:self action:@selector(deleteAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _deleteBtn;
}

@end
