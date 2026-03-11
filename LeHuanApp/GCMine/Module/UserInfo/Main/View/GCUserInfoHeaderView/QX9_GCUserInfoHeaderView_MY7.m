//
//  GCUserInfoHeaderView.m
//  GCMine
//
//  Created by Yufei on 2022/1/15.
//

#import "QX9_GCUserInfoHeaderView_MY7.h"
#import "GCPublic.h"

#import "UILabel+YBAttributeTextTapAction.h"
//#import "QX9_GCUserInfoVoiceView_MY7.h"



#import "SDCycleScrollView+Addition.h"
#import "QX9_GCUserInfoHeaderScrollCell_MY7.h"
#import <AFBrowser/AFPlayerView.h>
#import "SDCollectionViewCell.h"



#import "QX9_GCPageControl_MY7.h"

@class QX9_GCAlbumPhotoModel_MY7;

@interface QX9_GCUserInfoHeaderView_MY7 ()<SDCycleScrollViewDelegate,SDCycleScrollViewCusDelegate>



// 轮播图片索引
@property (nonatomic, strong) UILabel * indexNumLab;
// 音频播放/录制
//@property (nonatomic, strong) QX9_GCUserInfoVoiceView_MY7 * voicePlayV;
// 守护


@property (nonatomic, strong)UIView *bottomInfoView;

// 昵称
@property (nonatomic, strong) UILabel * nickNameLab;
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

/// 用户拖动滚动，照片墙
@property (nonatomic, assign) BOOL photoBannerUserDrag;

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
    
    [self queryUserOnline];
    
    BOOL isUserSelf = (userDetail.user.userId == MWCache.user.userId);
    
    BOOL isFollowed = userDetail.user.isAttention;
    //自身的不显示关注
    if (isUserSelf) {
        isFollowed = YES;
    }
    self.followBtn.hidden = isFollowed;
    
    NSString * shotHeartStr =  (userDetail.user.beLikeNum > 0)?
                                [NSString stringWithFormat:@"%@%@",@" · 被咨询",[NSString getNumWithNum:userDetail.user.beLikeNum]]:
                                @"";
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
        otherInfoStr = [NSString stringWithFormat:@"ID:%@%@%@",userDetail.user.account, distanceString,shotHeartStr];
    }

    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:otherInfoStr];
    self.otherInfoLab.attributedText = attStr;
    [self.otherInfoLab yb_addAttributeTapActionWithStrings:@[shotHeartStr] tapClicked:^(UILabel *label, NSString *string, NSRange range, NSInteger index) {
        
    }];
    
    //音频
    [self setUpAudioData:userDetail];
    
    
    //添加sign
    BOOL isMale = (userDetail.user.gender != GCGenderTypeMale)?NO:YES;
    NSMutableArray * signDataArr = [NSMutableArray array];
    [signDataArr addObject:@{@"type":isMale?@(GCSignViewTypeAgeMale):@(GCSignViewTypeAgeFemale),@"value":[NSDate getAgeWithTimeStap:userDetail.user.birthDay]}];
    
    //隐藏财富魅力
    if ((!isUserSelf && !userDetail.privacy.hideWealth) || isUserSelf) {
        
        if (userDetail.user.wealth.level > 0) {
            [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(userDetail.user.wealth.level)]}];
        }
        if (userDetail.user.charm.level > 0) {
            [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(userDetail.user.charm.level)]}];
        }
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

}


- (void)setUpAudioData:(GCUserDetailModel *)userDetail
{
   

}

/// 照片墙数据
/// @param photoArr 图片数组
- (void)setPhotoArr:(NSArray <QX9_GCAlbumPhotoModel_MY7 *> *)photoArr {
    

    
    
    if(!_photosArr){
        _photosArr = [NSMutableArray array];
    }else{
        [_photosArr removeAllObjects];
    }
    
//    // 视频信息
//    if(self.userInfo.videoPhoto && self.userInfo.videoLink){
//        self.scrImgV.autoScroll = NO;
//        GCVideoRecommendModel *videoInfo =  GCVideoRecommendModel.new;
//        videoInfo.url = self.userInfo.videoLink;
//        videoInfo.cover = self.userInfo.videoPhoto;
//        videoInfo.browserItem.muteOption = AFPlayerMuteOptionNever;
//        videoInfo.browserItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
//        
//        QX9_GCAlbumPhotoModel_MY7 *photoModel = [QX9_GCAlbumPhotoModel_MY7 new];
//        photoModel.src = videoInfo.cover;
//        photoModel.isVideo = YES;
//        photoModel.videoInfo = videoInfo;
//        [_photosArr addObject:photoModel];
//        
//    }
    
    // 头像信息
    QX9_GCAlbumPhotoModel_MY7 * headerPhoto = [QX9_GCAlbumPhotoModel_MY7 new];
    headerPhoto.src = [self.userInfo.user.avatar gc_imageUrlWithQuality:100];
    [_photosArr addObject:headerPhoto];
    
    NSArray * imgUrls = [self.photosArr valueForKeyPath:@"src"];
    self.scrImgV.imageURLStringsGroup = imgUrls;
    self.totalImgNum = (int)self.scrImgV.imageURLStringsGroup.count;
   // self.indexNumLab.hidden = self.totalImgNum?NO:YES;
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
    
    
    CGFloat bottomInfoOffsetY = 20;
    
    CGFloat imgRate = 1.1;
    
    [self.scrImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.width.mas_equalTo(Screen_W);
        make.height.mas_equalTo(ceilf(Screen_W*imgRate));
    }];
    [self addSubview:self.pageCtl];
    
    
    
    [self.pageCtl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-10);
        make.left.mas_equalTo(10);
        make.height.mas_equalTo(7);
        make.bottom.equalTo(self.scrImgV.mas_bottom).offset(-bottomInfoOffsetY-25);
    }];
   
    
    
    [self addSubview:self.indexNumLab];
    [self.indexNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.bottom.equalTo(self.scrImgV).offset(-20);
    }];
    self.indexNumLab.hidden = YES;
    
    [self addSubview:self.bottomInfoView];
    
    CGFloat nickTopY = 15;
    CGFloat nickNameH = 22;
    CGFloat nick_other_topy = 6;
    CGFloat otherLbH = 14;
    CGFloat other_sign_topy = 10;
    CGFloat signH = 20;
    CGFloat bottomY = 10;
    CGFloat otherInfoH = nickTopY +nickNameH+nick_other_topy+otherLbH+other_sign_topy +signH+bottomY;
    
    self.bottomInfoView.frame = CGRectMake(0, 0, Screen_W, otherInfoH);
    self.bottomInfoView.cornerTop = 16;
    [self.bottomInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.scrImgV.mas_bottom).offset(-bottomInfoOffsetY);
        make.left.right.offset(0);
        make.height.equalTo(@(otherInfoH));
        //make.bottom.offset(0);
    }];
    
    
    [self.bottomInfoView addSubview:self.nickNameLab];
    [self.nickNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        //make.top.equalTo(self.followBtn);
        make.top.equalTo(self.bottomInfoView.mas_top).offset(nickTopY);
        make.right.lessThanOrEqualTo(self.mas_right).offset(-120);
        make.height.equalTo(@(nickNameH));
    }];
    
    [self.bottomInfoView addSubview:self.otherInfoLab];
    [self.otherInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.followBtn.mas_bottom).offset(6);
        make.top.equalTo(self.nickNameLab.mas_bottom).offset(nick_other_topy);
        make.left.equalTo(self.nickNameLab.mas_left);
        make.right.lessThanOrEqualTo(@(-16));
        make.height.equalTo(@(otherLbH));
    }];
    [self.otherInfoLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    
    [self.bottomInfoView addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nickNameLab.mas_left).offset(0);
        make.top.equalTo(self.otherInfoLab.mas_bottom).offset(10);
        make.height.mas_equalTo(signH);
       
    }];
    
    [self.bottomInfoView addSubview:self.followBtn];
    [self.followBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.bottomInfoView.mas_centerY);
        make.width.mas_equalTo(54);
        make.height.mas_equalTo(22);
    }];
    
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
//    LHLog(@"---点击了第%ld张图片", (long)index);
    !self.imgScanBlk?:self.imgScanBlk(index, self.photosArr);

}
// 滚动到第几张图回调
- (void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didScrollToIndex:(NSInteger)index
{
//    LHLog(@">>>>>> 滚动到第%ld张图", (long)index);
    self.indexNumLab.text =  [NSString stringWithFormat:@"%ld/%d",(long)(index +1),self.totalImgNum];
    if (self.photoBannerUserDrag) {
        self.photoBannerUserDrag = NO;
//        LHLog(@"---用户手动拖动");
    }
    if (!self.scrImgV.autoScroll) {

        if (index == 0) {
          //  [AFPlayerView stopPlayer:GCPlayerId_UserInfoVideoReocommend];
            
            NSInteger currentIndex = [cycleScrollView performSelector:@selector(currentIndex)];
            UICollectionView *collectionView = [cycleScrollView performSelector:@selector(mainView)];
            QX9_GCUserInfoHeaderScrollCell_MY7 *cell = [collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForRow:currentIndex inSection:0]];
           // [cell pauseVideoPlayer];
            // 先stop，不然会闪退,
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
    if (item.videoInfo.url.length) {
        //在这里调用
        [customCell startVideoPlayer];
    }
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

/// 录制音频
- (void)goRecordAction {
    !self.recordVoiceBlk?:self.recordVoiceBlk();
}

#pragma mark- Getting



- (SDCycleScrollView *)scrImgV {
    if (!_scrImgV) {
        _scrImgV = [SDCycleScrollView cycleScrollViewWithFrame:CGRectMake(0, 0, Screen_W, ceilf(Screen_W*300/375)) delegate:self placeholderImage:nil];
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
        _pageCtl.dotImage = [UIImage imageNamed:@"banner_page_normal"];
        _pageCtl.currentDotImage = [UIImage imageNamed:@"banner_page_select"];
        _pageCtl.useImage = YES;
        _pageCtl.alignment = GCPageControlAlignmentLeft;
    }
    return _pageCtl;
}


- (UILabel *)indexNumLab {
    if (!_indexNumLab) {
        _indexNumLab = [[UILabel alloc] init];
        _indexNumLab.textColor = [UIColor whiteColor];
        _indexNumLab.font = Fnt(12);
    }
    return _indexNumLab;
}
        
 
//- (QX9_GCUserInfoVoiceView_MY7 *)voicePlayV {
//    if (!_voicePlayV) {
//        _voicePlayV = [[QX9_GCUserInfoVoiceView_MY7 alloc] init];
//        _voicePlayV.backgroundColor = [UIColor whiteColor];
//    }
//    return _voicePlayV;
//}
        
 

- (UIView *)bottomInfoView
{
    if (!_bottomInfoView) {
        _bottomInfoView = UIView.new;
        _bottomInfoView.backgroundColor = [UIColor whiteColor];
    }
    return _bottomInfoView;
}

- (UILabel *)nickNameLab {
    if (!_nickNameLab) {
        _nickNameLab = [[UILabel alloc] init];
        _nickNameLab.textColor = GCColor_Text1;
        _nickNameLab.font = Fnt(20);
    }
    return _nickNameLab;
}

- (UIButton *)followBtn {
    if (!_followBtn) {
        _followBtn = [UIButton new];
        _followBtn.backgroundColor = [UIColor whiteColor];
       [_followBtn addTarget:self action:@selector(followAction)  forControlEvents:UIControlEventTouchUpInside];
       // [_followBtn setImage:[UIImage imageNamed:@"followAdd"] forState:UIControlStateNormal];
        [_followBtn setTitle:@"关注" forState:UIControlStateNormal];
        [_followBtn setTitleColor:Color(@"#FF4CD1") forState:UIControlStateNormal];
        _followBtn.titleLabel.font = Fnt(14);
        
        _followBtn.layer.cornerRadius = 11;
        _followBtn.clipsToBounds = YES;
        _followBtn.layer.borderColor = Color(@"#FF4CD1").CGColor;
        _followBtn.layer.borderWidth = 1;
        
       // [_followBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:3.5];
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
        _otherInfoLab.font = Fnt(11);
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

#pragma mark - 查询用户状态

- (void)queryUserOnline
{
   
}


@end



