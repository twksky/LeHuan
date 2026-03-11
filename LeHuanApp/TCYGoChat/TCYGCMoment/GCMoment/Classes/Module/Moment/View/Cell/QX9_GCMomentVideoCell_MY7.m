//
//  GCMomentVideoCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentVideoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCMomentModuleService.h>
#import "QX9_GCMomentVideoCellItem_MY7.h"
#import "NSString+Extension.h"

@interface QX9_GCMomentVideoCell_MY7 ()
//视频预览图层
@property (nonatomic, strong) UIImageView *videoCover;
//视频标识
@property (nonatomic, strong) UIImageView *videoStateView;
//视频播放器
@property (nonatomic, strong) id videoPlayer;
@end

@implementation QX9_GCMomentVideoCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self.bodyView addSubview:self.videoCover];
    }
    return self;
}

/// 通过item加载cell
- (void)reloadWithItem:(GCMomentBaseCellItem *)item {
    [super reloadWithItem:item];
    if (![item isKindOfClass:QX9_GCMomentVideoCellItem_MY7.class]) {
        return;
    }

    QX9_GCMomentVideoCellItem_MY7 *cItem = (QX9_GCMomentVideoCellItem_MY7 *)item;
    if ([MWCache.blockVideoUrls containsObject:cItem.video.url]) {
        [self.videoCover setImage:PlaceholderVideo_Failed];
        UIView *v = [self.videoCover viewWithTag:100000];
        v.hidden = YES;
    } else {
        UIView *v = [self.videoCover viewWithTag:100000];
        v.hidden = NO;
        [self.videoCover sd_setImageWithURL:[NSURL URLWithString:[cItem.video.coverUrl gc_imageUrlWithQuality:60]] placeholderImage:PlaceholderImage_Default];
    }
    CGSize bodySize = [cItem videoContentSize];
    [self.bodyView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_greaterThanOrEqualTo(bodySize.height);
    }];
    self.videoCover.frame = CGRectMake(0, 0, bodySize.width, bodySize.height);
}

- (void)videoTapAction {
    QX9_GCMomentVideoCellItem_MY7 *cItem = (QX9_GCMomentVideoCellItem_MY7 *)self.item;
    if ([MWCache.blockVideoUrls containsObject:cItem.video.url]) {
        return;
    }
    !cItem.videoClickHandler ?: cItem.videoClickHandler(cItem);
}

#pragma mark - GCMomentCellBrowserProtocol
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index {
    return self.videoCover;
}

#pragma mark - Getter

- (UIImageView *)videoCover {
    if (!_videoCover) {
        _videoCover = [[UIImageView alloc] init];
        _videoCover.userInteractionEnabled = YES;
        UIImageView *indicator = [[UIImageView alloc] initWithImage:[GCMomentModuleService imageNamed:@"moment_icon_video_indicator"]];
        indicator.tag = 100000;
        [_videoCover addSubview:indicator];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoTapAction)];
        [_videoCover addGestureRecognizer:tapGesture];
        [indicator mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(44, 44));
            make.center.mas_equalTo(0);
        }];
        _videoCover.layer.masksToBounds = YES;
        _videoCover.layer.cornerRadius = 6.f;
    }
    return _videoCover;
}

@end
