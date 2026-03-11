//
//  GCUserInfoHeaderView.m
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//

#import "QX9_GCUserInfoHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>

#import <GCPublic/GCMineModuleService.h>
#import "QX9_GCAngelCircleView_MY7.h"

#import "UILabel+YBAttributeTextTapAction.h"
#import "QX9_GCUserInfoVoiceView_MY7.h"
#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/GCDataSource.h>

#import "SDCycleScrollView+Addition.h"
#import "QX9_GCUserInfoHeaderScrollCell_MY7.h"
#import <AFBrowser/AFPlayerView.h>
#import "SDCollectionViewCell.h"
#import <GCPublic/QX9_GCOnlineLabelView_MY7.h>
#import "TCYGCApi+IM.h"
#import "QX9_GCWeiChatView_MY7.h"
#import "QX9_GCCommonUserGuidanceView_MY7.h"
#import "QX9_GCPageControl_MY7.h"

@class QX9_GCAlbumPhotoModel_MY7;

@interface QX9_GCUserInfoHeaderView_MY7 ()<SDCycleScrollViewDelegate,SDCycleScrollViewCusDelegate>



// 轮播图片索引
@property (nonatomic, strong) UILabel * indexNumLab;
// 音频播放/录制
@property (nonatomic, strong) QX9_GCUserInfoVoiceView_MY7 * voicePlayV;
// 守护
//@property (nonatomic, strong) GCProtectView * protectV;
// 昵称
@property (nonatomic, strong) UILabel * nickNameLab;
// vip标识
@property (nonatomic, strong) UIImageView *vipImgView;
// 关注按钮
@property (nonatomic, strong) UIButton * followBtn;
// 用户 标签 vip 年龄 土豪等级 魅力等级
@property (nonatomic, strong) UIView * signV;
//其他信息  id 距离 被心动
@property (nonatomic, strong) UILabel * otherInfoLab;

// 徽章
@property (nonatomic, strong) UIView * badgeV;

/// 总照片数
@property (nonatomic, assign) int totalImgNum;

@property (nonatomic, strong) GCUserDetailModel * userInfo;
// 滚动当前页
@property (nonatomic, assign) NSInteger scrollIndex;
//
///// 照片墙数据
//@property (nonatomic, strong) NSArray <GCAlbumPhotoModel *> * photosArr;

/// 照片墙数据
@property (nonatomic, strong) NSMutableArray <QX9_GCAlbumPhotoModel_MY7 *> * photosArr;

// 在线标识
@property (nonatomic,strong)QX9_GCOnlineLabelView_MY7 *onlineView;

@property (nonatomic,strong)QX9_GCWeiChatView_MY7 *weichatView;

/// 用户拖动滚动，照片墙
@property (nonatomic, assign) BOOL photoBannerUserDrag;

// 守护天使
@property (nonatomic ,strong)QX9_GCAngelCircleView_MY7 *angelView;

//@property (nonatomic ,weak)QX9_GCUserInfoHeaderScrollCell_MY7 *headerUserCell;

/// 分页
@property (nonatomic, strong) QX9_GCPageControl_MY7 *pageCtl;


@end

@implementation QX9_GCUserInfoHeaderView_MY7
#pragma mark- Data

- (NSString *)distanceString:(GCUserDetailModel *)userDetail
{
    if(userDetail.distance <= 0){
        return @"";
    }
    if(userDetail.distance > 100*1000){
        return @"同城";
    }
    return [NSString getDistanceString:userDetail.distance];
}

- (void)setData:(GCUserDetailModel *)userDetail {
    
    self.userInfo = userDetail;

    
    __weak typeof(self) weakSelf = self;
    
    self.nickNameLab.text = userDetail.user.disPlayName;
    GCSetRedUserName(userDetail.user,self.nickNameLab);
    
    self.vipImgView.hidden = ![userDetail.user.vip isVip];
    
    
    [self queryUserOnline];
    
    BOOL isUserSelf = (userDetail.user.userId == MWCache.user.userId);
    
    [self.weichatView uptateOtherUser:userDetail.user];
    
    BOOL isFollowed = userDetail.user.isAttention;
    //自身的不显示关注
    if (isUserSelf) {
        isFollowed = YES;
    }
    self.followBtn.hidden = isFollowed;
    
//    NSString * shotHeartStr =  (userDetail.user.beLikeNum > 0)?
//                                [NSString stringWithFormat:@"%@%@",@" · 被心动",[NSString getNumWithNum:userDetail.user.beLikeNum]]:
//                                @"";
    NSString * shotHeartStr = @"";
    NSString * otherInfoStr = nil;
    if (isUserSelf) {
        
        NSString * praiseStr =  @"";//(userDetail.user.beThumbsUp > 0)?[NSString stringWithFormat:@" · 获赞数%@",[NSString getNumWithNum:userDetail.user.beThumbsUp]]:@"";
        
        otherInfoStr = [NSString stringWithFormat:@"ID:%@%@%@",userDetail.user.account,praiseStr,shotHeartStr];
    } else {

        NSString *distanceString = [self distanceString:userDetail];
        if(distanceString.length){
            distanceString = [NSString stringWithFormat:@" · %@",distanceString];
        }
        
//        otherInfoStr = [NSString stringWithFormat:@"ID:%@%@%@",userDetail.user.account, (userDetail.distance)?[NSString stringWithFormat:@" · %.2fkm",(userDetail.distance < 10)?0.01:userDetail.distance/1000]:@"",shotHeartStr];
//        otherInfoStr = [NSString stringWithFormat:@"ID:%@%@%@",userDetail.user.account, distanceString,shotHeartStr];
        otherInfoStr = [NSString stringWithFormat:@"ID:%@",userDetail.user.account];
    }

    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:otherInfoStr];
    self.otherInfoLab.attributedText = attStr;
    [self.otherInfoLab yb_addAttributeTapActionWithStrings:@[shotHeartStr] tapClicked:^(UILabel *label, NSString *string, NSRange range, NSInteger index) {
            
        [weakSelf shotHeartAction];
        
    }];
    
    //音频
    [self setUpAudioData:userDetail];

    //守护头像
    //[self.protectV setProtectUser:userDetail];
    
 //   self.angelView.hidden = isUserSelf;
    
    [self.angelView updateView:userDetail];
    
    
   
//    //隐藏守护天使
//    if (userDetail.privacy.hideGuardAngel) {
//        self.protectV.hidden = YES;
//    }
    ///1.1.0 隐藏所有守护功能
   // self.protectV.hidden = YES;
    
    //添加sign
    BOOL isMale = (userDetail.user.gender != GCGenderTypeMale)?NO:YES;
    NSMutableArray * signDataArr = [NSMutableArray array];
    
    NSString *ageValue = [NSDate getAgeWithTimeStap:userDetail.user.birthDay];
    
    if (userDetail.changeAge) {
        ageValue = [NSString stringWithFormat:@"%@(自定义)",ageValue];
    }
    
    
    [signDataArr addObject:@{@"type":isMale?@(GCSignViewTypeAgeMale):@(GCSignViewTypeAgeFemale),@"value":ageValue}];
    
    //隐藏财富魅力
    if ((!isUserSelf && !userDetail.privacy.hideWealth) || isUserSelf) {
        
        if (userDetail.user.wealth.level > 0) {
            [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(userDetail.user.wealth.level)]}];
        }
        if (userDetail.user.charm.level > 0) {
            [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(userDetail.user.charm.level)]}];
        }
    }

    if (userDetail.user.noble) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeNoble),@"value":userDetail.user.noble.name,@"iconUrl":userDetail.user.noble.icon?:@""}];
    }
    
    if(!self.vipImgView.hidden){
        [self.signV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLab.mas_left).offset(23);
        }];
    }
    
    QX9_GCSignView_MY7 * signNext = nil;
    [self.signV.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i = 0; i < signDataArr.count; i ++) {
        NSDictionary * signDic = signDataArr[i];
        
        QX9_GCSignView_MY7 * signItem = [[QX9_GCSignView_MY7 alloc] init];
        [signItem setDataWithType:[signDic[@"type"] intValue] level:signDic[@"value"] iconUrl:signDic[@"iconUrl"]];
        [self.signV addSubview:signItem];
        [signItem mas_makeConstraints:^(MASConstraintMaker *make) {
            if (signNext) {
                make.left.equalTo(signNext.mas_right).offset(5);
            } else {
                make.left.offset(0);
            }
            make.top.offset(0);
        }];
        signNext = signItem;
        
        if (i == (signDataArr.count - 1)) {
            [signItem mas_updateConstraints:^(MASConstraintMaker *make) {
                make.right.offset(-5);
            }];
        }
        
        [signItem setClickBlk:^(GCSignViewType type) {
            [weakSelf signClickWithType:type];
        }];
    }
    
    [self showWechatGuideView];
}


- (void)setUpAudioData:(GCUserDetailModel *)userDetail
{
    BOOL isUserSelf = (userDetail.user.userId == MWCache.user.userId);
    
    if (userDetail.user.voiceSignature.length) {
        //去播放
        self.voicePlayV.isRecord = NO;
        
        [self.voicePlayV setupAudioItemWithUrl:userDetail.user.voiceSignature
                                      duration:userDetail.user.voiceLen
                                     praiseNum:userDetail.user.beThumbsUp
                                      isPraise:NO];
        //有音频 获取点赞状态 数量
        WeakSelf(self);
        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            if (response.isSuccess) {
                int numOfPraise = [response.data[@"num"] intValue];
                BOOL thumbsUp = [response.data[@"thumbsUp"] boolValue];
               
                [self.voicePlayV updatePraiseNum:numOfPraise praised:thumbsUp];
                
            } else {
//                MWToast.showMsg(response.msg);
            }
        }] getVoiceSignIsPraised:userDetail.user.userId];
      
        //点赞
        [self.voicePlayV setPraiseBlk:^{
            
            
            StrongSelf(self);
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    int numOfPraise = [response.data[@"num"] intValue];
                    BOOL thumbsUp = [response.data[@"thumbsUp"] boolValue];
                   
                    [self.voicePlayV updatePraiseNum:numOfPraise praised:thumbsUp];
                    
                } else {
    //                MWToast.showMsg(response.msg);
                }
            }] voiceSignPraise:userDetail.user.userId];
        }];
        
        [self.voicePlayV setPlayBlk:^(BOOL isPlay) {
            
            [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
           
        }];
        
        BOOL hasVideo = userDetail.videoLink.length > 0;
        // 用户已注销 没有视频
        if ((self.userInfo.user.revoked != GCAccountRevokedStatusRevoked) && !hasVideo) {
            //自动播放
            [self.voicePlayV autoPlayVoice];
        }
    } else {
        //未录制
        if (isUserSelf) {
            self.voicePlayV.isRecord = YES;

            //去录制
            WeakSelf(self);
            [self.voicePlayV setGoRecordBlk:^{
                StrongSelf(self);
                //判断审核状态
                WeakSelf(self);
                
                [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    StrongSelf(self);
                    if (response.isSuccess) {
      
                        GCVoiceSignRecordStatusType status = (GCVoiceSignRecordStatusType)[response.data[@"status"] intValue];
//                        NSString * msg = response.data[@"msg"];
                        if (status == GCVoiceSignRecordStatusTypeNone || status == GCVoiceSignRecordStatusTypeNormal) {
                            //去录制
                            [self goRecordAction];
                        } else if (status == GCVoiceSignRecordStatusTypeReview) {
                            MWToast.showMsg(@"语音签名审核中，暂无法录制");
                        }
                      
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }] getVoiceSignRecordStatus];
                
            }];
        } else {
            self.voicePlayV.hidden = YES;
        }
    }
}

/// 照片墙数据
/// @param photoArr 图片数组
- (void)setPhotoArr:(NSArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr {
    
   /*
    if (photoArr.count) {
        self.photosArr = [NSArray arrayWithArray:photoArr];
        
        NSMutableArray * newImgUrls = [NSMutableArray array];
        for (QX9_GCAlbumPhotoModel_MY7 *photoModel in self.photosArr) {
            [newImgUrls addObject:[photoModel.src gc_imageUrlWithQuality:100]];
            if (photoModel.isVideo) {
                self.scrImgV.autoScroll = NO;
            }
        }
    
        self.scrImgV.imageURLStringsGroup = newImgUrls;
        self.totalImgNum = (int)self.scrImgV.imageURLStringsGroup.count;
        self.indexNumLab.hidden = self.totalImgNum?NO:YES;
        self.indexNumLab.text =  [NSString stringWithFormat:@"%d/%d",1,self.totalImgNum];
    } else {
        //没有 显示头像
        QX9_GCAlbumPhotoModel_MY7 * headerPhoto = [QX9_GCAlbumPhotoModel_MY7 new];
        headerPhoto.src = [self.userInfo.user.avatar gc_imageUrlWithQuality:100];
        self.photosArr = @[headerPhoto];
        NSArray * imgUrls = [self.photosArr valueForKeyPath:@"src"];
        self.scrImgV.imageURLStringsGroup = imgUrls;
        self.totalImgNum = (int)self.scrImgV.imageURLStringsGroup.count;
        self.indexNumLab.hidden = self.totalImgNum?NO:YES;
        self.indexNumLab.text =  [NSString stringWithFormat:@"%d/%d",1,self.totalImgNum];
        
    }*/
    
    
    if(!_photosArr){
        _photosArr = [NSMutableArray array];
    }else{
        [_photosArr removeAllObjects];
    }
    
    
    // 视频信息
    if(self.userInfo.videoPhoto && self.userInfo.videoLink){
        self.scrImgV.autoScroll = NO;
        GCRecommendVideoInfo *videoInfo =  GCRecommendVideoInfo.new;
        videoInfo.url = self.userInfo.videoLink;
        videoInfo.cover = self.userInfo.videoPhoto;
        videoInfo.browserItem.muteOption = AFPlayerMuteOptionNever;
        videoInfo.browserItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
        
        QX9_GCAlbumPhotoModel_MY7 *photoModel = [QX9_GCAlbumPhotoModel_MY7 new];
        photoModel.src = videoInfo.cover;
        photoModel.isVideo = YES;
        photoModel.videoInfo = videoInfo;
        [_photosArr addObject:photoModel];
        
    }
    
    // 头像信息
    QX9_GCAlbumPhotoModel_MY7 * headerPhoto = [QX9_GCAlbumPhotoModel_MY7 new];
    headerPhoto.src = [self.userInfo.user.avatar gc_imageUrlWithQuality:100];
    [_photosArr addObject:headerPhoto];
    
    NSArray * imgUrls = [self.photosArr valueForKeyPath:@"src"];
    self.scrImgV.imageURLStringsGroup = imgUrls;
    self.totalImgNum = (int)self.scrImgV.imageURLStringsGroup.count;
    self.indexNumLab.hidden = self.totalImgNum?NO:YES;
    self.indexNumLab.text =  [NSString stringWithFormat:@"%d/%d",1,self.totalImgNum];
    
    NSInteger currentIndex = (NSInteger)[self.scrImgV performSelector:@selector(currentIndex)];
    currentIndex = currentIndex % self.totalImgNum;
    if (!self.scrImgV.autoScroll && self.photosArr.count) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self cycleScrollView:self.scrImgV didScrollToIndex:currentIndex];
        });
    }
    
    self.pageCtl.numberOfPages = imgUrls.count;
}

/// 重新播放视频
- (void)startPlayVideoIfNeed {
    if (!self.scrImgV.autoScroll && self.scrollIndex == 0 /*&& self.headerUserCell*/) {
       [AFPlayerView playPlayer:GCPlayerId_UserInfoVideoReocommend];
        
        //[self.headerUserCell startVideoPlayer];
    }
}

#pragma mark- init
//- (instancetype)initWithFrame:(CGRect)frame {
//    if (self = [super initWithFrame:frame]) {
//        [self setupView];
//    }
//    return self;
//}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

//视图配置
- (void)setupView {
    //view add
    self.scrImgV.backgroundColor = GCColor_Background;
    [self addSubview:self.scrImgV];
    [self.scrImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.width.mas_equalTo(Screen_W);
        make.height.mas_equalTo(ceilf(Screen_W*300.0/375));
    }];
    [self addSubview:self.pageCtl];
    [self.pageCtl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-10);
        make.left.mas_equalTo(10);
        make.height.mas_equalTo(7);
        make.bottom.equalTo(self.scrImgV.mas_bottom).offset(-5);
    }];
   
    
    
    [self addSubview:self.indexNumLab];
    [self.indexNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.bottom.equalTo(self.scrImgV).offset(-10);
    }];
    
    [self addSubview:self.voicePlayV];
    [self.voicePlayV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(0);
        make.centerY.equalTo(self.scrImgV).offset(-8);
        make.width.mas_equalTo(64);
        make.height.mas_equalTo(32);
    }];
    
    [self addSubview:self.weichatView];
    CGFloat weiChatH = self.weichatView.frame.size.height;
    CGFloat weiChatW = self.weichatView.frame.size.width;
    [self.weichatView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.voicePlayV.mas_bottom).offset(20);
        make.right.offset(0);
        make.height.equalTo(@(weiChatH));
        make.width.equalTo(@(weiChatW));
    }];
    
    [self addSubview:self.angelView];
    CGFloat angelViewW = self.angelView.size.width;
    CGFloat angelViewH = self.angelView.size.height;
    [self.angelView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.mas_right).offset(-10);
        make.width.mas_equalTo(angelViewW);
        make.height.mas_equalTo(angelViewH);
        make.centerY.equalTo(self.scrImgV.mas_bottom).offset(-20);
    }];
    
//    [self addSubview:self.protectV];
//    [self.protectV mas_makeConstraints:^(MASConstraintMaker *make) {
//
//        make.centerX.offset(0);
//        make.width.mas_equalTo(70);
//        make.height.mas_equalTo(70);
//        make.centerY.equalTo(self.scrImgV.mas_bottom);
//    }];
    
//    [self addSubview:self.followBtn];
//    [self.followBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.offset(-16);
//        //make.top.equalTo(self.protectV.mas_bottom).offset(20);
//        make.top.equalTo(self.scrImgV.mas_bottom).offset(20);
//        make.width.mas_equalTo(50);
//        make.height.mas_equalTo(22);
//    }];
    
    [self addSubview:self.nickNameLab];
    [self.nickNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        //make.top.equalTo(self.followBtn);
        make.top.equalTo(self.scrImgV.mas_bottom).offset(15);
        make.right.lessThanOrEqualTo(self.mas_right).offset(-120);
        make.height.equalTo(@(22));
    }];
    
    
    [self addSubview:self.onlineView];
    CGFloat onlineH = [self.onlineView height];
    [self.onlineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.nickNameLab.mas_centerY);
        make.height.equalTo(@(onlineH));
        make.left.equalTo(self.nickNameLab.mas_right).offset(3);
    }];
    
    
    [self addSubview:self.otherInfoLab];
    [self.otherInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.followBtn.mas_bottom).offset(6);
        make.top.equalTo(self.nickNameLab.mas_bottom).offset(6);
        make.left.equalTo(self.nickNameLab.mas_left);
        make.right.lessThanOrEqualTo(@(-16));
        make.height.greaterThanOrEqualTo(@13);
    }];
    [self.otherInfoLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    
    [self addSubview:self.vipImgView];
    
    [self addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nickNameLab.mas_left).offset(0);
        make.top.equalTo(self.otherInfoLab.mas_bottom).offset(10);
        make.height.mas_equalTo(20);
        make.bottom.offset(-24);
    }];
    
    [self.vipImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nickNameLab);
        make.centerY.equalTo(self.signV.mas_centerY).offset(-3);
        make.width.equalTo(@(20));
        make.height.equalTo(@(10));
    }];
    
    [self addSubview:self.followBtn];
    [self.followBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        //make.top.equalTo(self.protectV.mas_bottom).offset(20);
       // make.top.equalTo(self.scrImgV.mas_bottom).offset(20);
        make.centerY.equalTo(self.signV.mas_centerY);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(22);
    }];
    
    
#warning ghx TODO 徽章
    
    [self layoutIfNeeded];
    
    CGFloat width = Screen_W;
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    
    CGRect newFrame = self.frame;
    newFrame.size.width = width;
    newFrame.size.height = height;
    self.frame = newFrame;
    
}

- (void)layoutSubviews {
    [super layoutSubviews];
}

#pragma mark - SDCycleScrollViewDelegate
//点击响应
- (void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didSelectItemAtIndex:(NSInteger)index
{
//    NSLog(@"---点击了第%ld张图片", (long)index);
    !self.imgScanBlk?:self.imgScanBlk(index, self.photosArr);

}
// 滚动到第几张图回调
- (void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didScrollToIndex:(NSInteger)index
{
//    NSLog(@">>>>>> 滚动到第%ld张图", (long)index);
    self.indexNumLab.text =  [NSString stringWithFormat:@"%ld/%d",(long)(index +1),self.totalImgNum];
    if (self.photoBannerUserDrag) {
        self.photoBannerUserDrag = NO;
//        NSLog(@"---用户手动拖动");
    }
    if (!self.scrImgV.autoScroll) {

        if (index == 0) {
            NSInteger currentIndex = [cycleScrollView performSelector:@selector(currentIndex)];
            UICollectionView *collectionView = [cycleScrollView performSelector:@selector(mainView)];
            QX9_GCUserInfoHeaderScrollCell_MY7 *cell = [collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForRow:currentIndex inSection:0]];
            [cell startVideoPlayer];
        } else {
            [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
        }
    }
    self.scrollIndex = index;
    self.pageCtl.currentPage = index;
}

- (Class)customCollectionViewCellClassForCycleScrollView:(SDCycleScrollView *)view {
    return QX9_GCUserInfoHeaderScrollCell_MY7.class;
}

- (void)setupCustomCell:(UICollectionViewCell *)cell forIndex:(NSInteger)index cycleScrollView:(SDCycleScrollView *)view {
    QX9_GCAlbumPhotoModel_MY7 *item = self.photosArr[index];
    QX9_GCUserInfoHeaderScrollCell_MY7 *customCell = (QX9_GCUserInfoHeaderScrollCell_MY7 *)cell;
    [customCell reloadCellWithImgUrl:item.src videoInfo:item.videoInfo];
}

- (void)cusScrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    self.photoBannerUserDrag = YES;
}

- (void)cusScrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
   
}


#pragma mark- Event

/// 关注
- (void)followAction {
    !self.followBlk?:self.followBlk(self.followBtn);
}



/// 标志点击
/// @param type 标志类型
- (void)signClickWithType:(GCSignViewType)type {
    
    !self.signBlk?:self.signBlk(self.userInfo,type);
}

/// 被心动文字点击
- (void)shotHeartAction {
    !self.shotHeartBlk?:self.shotHeartBlk();
}

/// 录制音频
- (void)goRecordAction {
    !self.recordVoiceBlk?:self.recordVoiceBlk();
}

#pragma mark- Getting
- (SDCycleScrollView *)scrImgV {
    if (!_scrImgV) {
        _scrImgV = [SDCycleScrollView cycleScrollViewWithFrame:CGRectMake(0, 0, Screen_W, ceilf(Screen_W*300/375)) delegate:self placeholderImage:[UIImage imageNamed:@"placeholder"]];
        _scrImgV.autoScrollTimeInterval = 1.5;
        _scrImgV.pageControlStyle = SDCycleScrollViewPageContolStyleNone;
        _scrImgV.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _scrImgV.bannerImageViewContentMode = UIViewContentModeScaleAspectFill;

        _scrImgV.cusDelegate = self;
    }
    return _scrImgV;
   
}

- (QX9_GCPageControl_MY7 *)pageCtl {
    if (!_pageCtl) {
        _pageCtl = [[QX9_GCPageControl_MY7 alloc] init];
        _pageCtl.hidesForSinglePage = YES;
        _pageCtl.dotSize = CGSizeMake(12, 7);
        _pageCtl.padding = -1;
        _pageCtl.dotImage = [GCModuleService imageNamed:@"banner_page_normal"];
        _pageCtl.currentDotImage = [GCModuleService imageNamed:@"banner_page_select"];
        _pageCtl.useImage = YES;
        _pageCtl.alignment = GCPageControlAlignmentLeft;
    }
    return _pageCtl;
}


- (UILabel *)indexNumLab {
    if (!_indexNumLab) {
        _indexNumLab = [[UILabel alloc] init];
        _indexNumLab.textColor = [UIColor whiteColor];
        _indexNumLab.font = GCFont_Medium(12);
    }
    return _indexNumLab;
}
        
 
- (QX9_GCUserInfoVoiceView_MY7 *)voicePlayV {
    if (!_voicePlayV) {
        _voicePlayV = [[QX9_GCUserInfoVoiceView_MY7 alloc] init];
        _voicePlayV.backgroundColor = [UIColor whiteColor];
    }
    return _voicePlayV;
}
        
 

        
 
- (UILabel *)nickNameLab {
    if (!_nickNameLab) {
        _nickNameLab = [[UILabel alloc] init];
        _nickNameLab.textColor = GCColor_Text1;
        _nickNameLab.font = GCFont_Regular(20);
    }
    return _nickNameLab;
}

- (UIImageView *)vipImgView
{
    if(!_vipImgView){
        _vipImgView = UIImageView.new;
        _vipImgView.image = [GCMineModuleService imageNamed:@"vip_label_title"];
    }
    return _vipImgView;
}

- (QX9_GCOnlineLabelView_MY7 *)onlineView
{
    if(!_onlineView){
        _onlineView = [[QX9_GCOnlineLabelView_MY7 alloc] initWithFontSize:12 style:GCOnlineLabelViewStyle_Block];
    }
    return _onlineView;
}

- (QX9_GCWeiChatView_MY7 *)weichatView
{
    if(!_weichatView){
        _weichatView = [[QX9_GCWeiChatView_MY7 alloc] init];
        
    }
    return _weichatView;
}

- (UIButton *)followBtn {
    if (!_followBtn) {
        _followBtn = [UIButton new];
        _followBtn.backgroundColor = [UIColor whiteColor];
       [_followBtn addTarget:self action:@selector(followAction)  forControlEvents:UIControlEventTouchUpInside];
        [_followBtn setImage:[GCMineModuleService imageNamed:@"followAdd"] forState:UIControlStateNormal];
        [_followBtn setTitle:@"关注" forState:UIControlStateNormal];
        [_followBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
        _followBtn.titleLabel.font = GCFont_Regular(12);
        
        _followBtn.layer.cornerRadius = 6;
        _followBtn.clipsToBounds = YES;
        _followBtn.layer.borderColor = GCColor_Main.CGColor;
        _followBtn.layer.borderWidth = 1;
        
        [_followBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:3.5];
    }
    return _followBtn;
}
        
 
- (UIView *)signV {
    if (!_signV) {
        _signV = [[UIView alloc] init];
    }
    return _signV;
}
        
 
- (UILabel *)otherInfoLab {
    if (!_otherInfoLab) {
        _otherInfoLab = [[UILabel alloc] init];
        _otherInfoLab.textColor = GCColor_Text4;
        _otherInfoLab.font = GCFont_Regular(11);
    }
    return _otherInfoLab;
}

- (UIView *)badgeV {
    if (!_badgeV) {
        _badgeV = [[UIView alloc] init];
        _badgeV.backgroundColor = [UIColor lightGrayColor];
    }
    return _badgeV;
}

- (UIView *)SDCycleScrollViewItemImageView:(NSInteger)index
{

    SDCollectionViewCell *cell = (SDCollectionViewCell *) [_scrImgV performSelector:@selector(collectionView:cellForItemAtIndexPath:)];
    
    return cell.imageView;
    
}

- (QX9_GCAngelCircleView_MY7 *)angelView{
    if(!_angelView){
        _angelView = [[QX9_GCAngelCircleView_MY7 alloc] init];
    }
    return _angelView;
}


#pragma mark - 查询用户状态

- (void)queryUserOnline
{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        if(!response.isSuccess){
            return;
        }
        if(![response.data isKindOfClass:[NSDictionary class]]){
            return;
        }
        NSDictionary *online = response.data[@"online"];
        if(![online isKindOfClass:[NSDictionary class]]){
            return;
        }
        
        NSDictionary *obDict = online[@(self.userInfo.user.userId).stringValue];
        int64_t stimestamp=  [response.data[@"timestamp"] longLongValue];
        
        GCUserOnlineItem *onlineItem = [GCUserOnlineItem generateOnlineItem:self.userInfo.user.userId map:obDict stimestamp:stimestamp];
        if(onlineItem){
           // [self.onlineView reloadWithOnlineTime:onlineItem.timestamp serverTime:onlineItem.serverTimestamp];
            [self.onlineView reloadWithOnlineItem:onlineItem];
        }
        [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_UserInfoDetailOnline object:onlineItem userInfo:nil];
 
        
    }] queryUserOnline:@[@(self.userInfo.user.userId)]];
    NSLog(@"在线状态--%@-%@",self,@[@(self.userInfo.user.userId)]);
}

- (void)showEditWeChatView
{
    [self.weichatView showEidtWeChatView];
}

#pragma mark - 添加引导图

- (void)showWechatGuideView
{
   // [self layoutIfNeeded];
    if(_userInfo.user.userId == MWCache.user.userId){
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [QX9_GCCommonUserGuidanceView_MY7 showEditWeChatGuidance:self.weichatView];
        });
    }else{
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [QX9_GCCommonUserGuidanceView_MY7 showInviteWeChatGuidance:self.weichatView completion:^{
                if(self.userInfo.angel.have && self.userInfo.angel.blur){
                    if (self.userInfo.angel.blur) {
                        [QX9_GCCommonUserGuidanceView_MY7 showBurGuardAngelGuidance:self.angelView];
                    }else{
                        [QX9_GCCommonUserGuidanceView_MY7 showGuardAngelGuidance:self.angelView];
                    }
                }else{
                    [QX9_GCCommonUserGuidanceView_MY7 showGuardAngelGuidance:self.angelView];
                }
            }];
        });
    }
}

@end



