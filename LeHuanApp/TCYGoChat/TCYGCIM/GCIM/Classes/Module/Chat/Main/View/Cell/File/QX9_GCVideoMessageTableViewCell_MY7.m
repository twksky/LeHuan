//
//  GCVideoMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCVideoMessageTableViewCell_MY7.h"

@interface QX9_GCVideoMessageTableViewCell_MY7 ()

/** 视频logo图片 */
@property (nonatomic, strong) UIImageView             *videoLogoImgView;

@end


@implementation QX9_GCVideoMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 图片
        _imgView = [UIImageView new];
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        _imgView.layer.cornerRadius = CornerRadius_Medium;
        _imgView.layer.masksToBounds = YES;
        [self.boxView addSubview:_imgView];
        
        // logo
        _videoLogoImgView = [UIImageView new];
        _videoLogoImgView.image = [GCModuleService imageNamed:@"icon_video_logo"];
        [self.boxView addSubview:_videoLogoImgView];
        
        //布局
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0).priority(MASLayoutPriorityDefaultLow);
            make.width.offset(96);
            make.height.offset(134);
        }];
        [_videoLogoImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:data keyPath:MWProperty(data, reviewStatus) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateSubViews];
    }];
    [self updateSubViews];
}


/// 更新UI
- (void)updateSubViews {
    self.videoLogoImgView.hidden = NO;
    // 视频消息需要判断审核状态
    switch (self.data.reviewStatus) {
            // 审核中
        case GCMessageReviewStatusReviewing:
            self.imgView.image = PlaceholderImage_Default;
            break;
            
            // 审核不通过
        case GCMessageReviewStatusDisapproved:
            self.imgView.image = PlaceholderVideo_Failed;
            self.videoLogoImgView.hidden = YES;
            break;
            
            // 审核通过
        default: {
            GCVideoMessageContent *content = self.data.content;
            BOOL exists = [SDImageCache.sharedImageCache diskImageDataExistsWithKey:content.coverRelativePath];
            NSString *url = exists ? content.coverRelativePath : NoneNullString(content.remoteCoverUrl);
            [self.imgView sd_setImageWithURL:[NSURL URLWithString:url] placeholderImage:[UIImage imageWithColor:UIColor.whiteColor]];
        }
            break;
    }
}

@end
