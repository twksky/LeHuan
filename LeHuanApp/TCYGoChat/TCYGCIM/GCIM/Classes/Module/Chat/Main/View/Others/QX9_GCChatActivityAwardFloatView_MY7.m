//
//  GCChatActivityAwardFloatView.m
//  GCIM
//
//  Created by pst on 2022/3/30.
//

#import "QX9_GCChatActivityAwardFloatView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCChatActivityAwardFloatView_MY7()
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 文字背景 */
@property(nonatomic,strong)UIView *textBgView;
/* 文本  */
@property(nonatomic,strong)YYLabel *awardLab;
@end

@implementation QX9_GCChatActivityAwardFloatView_MY7

- (instancetype)init
{
    self = [super init];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
// data
-(void)setAwardTextWithModel:(GCMessage *)model;{
//    NSString *textString = @"恭喜 西索 在 快乐星球 内抽中价值199金币的";
    GCActivityGlobalNoticeMessageContent *content = model.content;
    NSString *text = [NSString stringWithFormat:@"恭喜 %@ 在 %@ 内抽中价值%lld金币的",content.nickname,content.activityName,content.coin/100];
    GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:content.giftId];
    WeakSelf(self);
    [self getGiftImageWithUrl:[giftModel.staticSrc gc_imageUrlWithQuality:20] completion:^(BOOL finished) {
        StrongSelf(self);
        [self setupAwardTextLabelWithContentText:text highlightText:content.giftName iconString:[giftModel.staticSrc gc_imageUrlWithQuality:20]];
    }];
}

#pragma mark - UI
-(void)configSubview{
    [self bgImg];
    [self textBgView];
    [self awardLab];
}


#pragma mark - lazy
-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
        _bgImg.contentMode = UIViewContentModeScaleAspectFill;
        _bgImg.image = [GCIMModuleService imageNamed:@"im_chat_activity_award_bg"];
        [self addSubview:_bgImg];
        [_bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.size.mas_equalTo(CGSizeMake(267, 31));
//            make.centerX.equalTo(self);
            make.edges.equalTo(self);
        }];
    }
    return _bgImg;
}
-(UIView *)textBgView{
    if (!_textBgView) {
        _textBgView = [UIView new];
        _textBgView.clipsToBounds = YES;
        [self.bgImg addSubview:_textBgView];
        [_textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(8);
            make.right.mas_equalTo(-8);
            make.height.mas_equalTo(14);
            make.bottom.mas_equalTo(-5);
        }];
    }
    return _textBgView;
}
-(YYLabel *)awardLab{
    if (!_awardLab) {
        _awardLab = [YYLabel new];
        _awardLab.textColor = GCColorFromString(@"EEEEEF");
        _awardLab.font = GCFont_Regular(11);
        [self.textBgView addSubview:_awardLab];
        [_awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.bottom.equalTo(self.textBgView);
        }];
    }
    return _awardLab;
}

#pragma mark - action
- (void)setupAwardTextLabelWithContentText:(NSString *)contentText highlightText:(NSString *)highlightText iconString:(NSString *)iconString{
    // 全文本
    NSMutableAttributedString *attrStr = [[NSMutableAttributedString alloc] initWithString:contentText];
    attrStr.yy_font = GCFont_Regular(11);
    attrStr.yy_color = GCColorFromString(@"EEEEEF");
    
    // 高亮礼物
    NSMutableAttributedString *giftAttr = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@" %@", highlightText]];
    giftAttr.yy_font = GCFont_Regular(11);
    giftAttr.yy_color = GCColorFromString(@"ACCDFF");
    [attrStr appendAttributedString:giftAttr];
    
    // 嵌入礼物图片
    UIImageView *iconImg = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 14, 14)];
    iconImg.contentMode = UIViewContentModeScaleAspectFill;
//    iconImg.image = [GCIMModuleService imageNamed:iconString];
    [iconImg sd_setImageWithURL:[NSURL URLWithString:iconString]];
    iconImg.backgroundColor = UIColor.clearColor;
    
    NSMutableAttributedString *attachment = [NSMutableAttributedString yy_attachmentStringWithContent:iconImg contentMode:UIViewContentModeCenter attachmentSize:CGSizeMake(14, 14) alignToFont:GCFont_Regular(11) alignment:YYTextVerticalAlignmentCenter];
    [attrStr appendAttributedString: attachment];
   
    
    self.awardLab.attributedText = attrStr;
    
//    [self setNeedsLayout];
}

// 执行文本滚动动画
-(void)startTextScrollAnimationDelay:(CGFloat)delay hideAlerterId:(int64_t)alerterId completion:(void (^)(void))completion{
    // 滚动速率
    CGFloat rate = 64.0/2.0;//每秒滚动的长度
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        __block CGRect frame = self.awardLab.frame;
        CGFloat w = (frame.size.width - (267 - 16));
        CGFloat duration = w/rate;
        if (frame.size.width > (267 - 16)) {
            [UIView animateWithDuration:duration delay:0 options:UIViewAnimationOptionCurveLinear animations:^{
                // 动画
                frame.origin.x = frame.origin.x - (frame.size.width - (267 - 16));
                self.awardLab.frame = frame;
            } completion:^(BOOL finished) {
                
                // 1秒后隐藏弹窗
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [MWAlerter hideAlerterId:alerterId];
                    completion();
                });
            }];
        }
        else{
            // 1秒后隐藏弹窗
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [MWAlerter hideAlerterId:alerterId];
                completion();
            });
        }
        
    });
}

// 下载礼物图片
- (void)getGiftImageWithUrl:(NSString *)url completion:(void (^)(BOOL finished))completion{
    if (!url.length) {
        completion(NO);
    }
    BOOL exist = [[SDImageCache sharedImageCache] diskImageDataExistsWithKey:url];
    if (exist) {
        completion(YES);
    }
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [[SDWebImageDownloader sharedDownloader] downloadImageWithURL:[NSURL URLWithString:url] completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, BOOL finished) {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                [[SDImageCache sharedImageCache] storeImageDataToDisk:data forKey:url];
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (error) {
                        completion(NO);
                    }
                    else{
                        completion(YES);
                    }
                    
                });
                
            });
        }];
    });

}
@end
