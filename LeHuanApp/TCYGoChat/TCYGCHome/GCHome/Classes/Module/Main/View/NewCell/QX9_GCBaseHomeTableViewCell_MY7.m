//
//  QX9_GCBaseHomeTableViewCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/30.
//

#import "QX9_GCBaseHomeTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHomeListItemGreetView_MY7.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCBaseHomeTableViewCell_MY7 ()


@property (nonatomic, strong)UILabel *nicknameLab;

//真人认证标识
//@property (nonatomic, strong) UIImageView *realPersonView;
//实名认证标识
//@property (nonatomic, strong) UIImageView *realNameView;

// vip 标识
@property (nonatomic, strong) UIImageView *vipImgView;

/** 基础信息lab */
@property (nonatomic, strong) UILabel *baseInfoLab;
/** 签名信息lab */
@property (nonatomic, strong) UILabel *signInfoLab;

/** 打招呼 */
@property (nonatomic, strong) QX9_GCHomeListItemGreetView_MY7 *greetView;

@property (nonatomic ,strong) UIImageView *creditImgV;

// 真人和实名都认证显示
@property (nonatomic, strong) UIImageView *authImgView;

@property (nonatomic, assign) CGFloat nameOffsetX ;

@end

@implementation QX9_GCBaseHomeTableViewCell_MY7

///新人标识背景图片
+(UIImage *)newSignImage {
    static UIImage *_newSignImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#F53A67", 1.0),GCColorFromStringA(@"#FF82A0", 0.9)];
        _newSignImg = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(25, 12) cornerRadiusArray:@[@0,@0,@6,@6]];
    });
    return _newSignImg;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        //[self configSubviews];
    }
    return self;
}


- (void)configSubviews
{
    
    CGFloat bgOffsetX = 10;
    
    [self.contentView addSubview:self.bgView];
    
    UIView *superView = self.bgView;
    
    CGFloat imgOffsetX = 6;
    CGFloat normalImgH = [QX9_GCBaseHomeTableViewCell_MY7 normalImgH];
    CGFloat imgNameX = 5;
    
    CGFloat imgTopY = [QX9_GCBaseHomeTableViewCell_MY7 imgTopY];
    
    // 昵称
    CGFloat nameX = imgOffsetX + normalImgH +imgNameX;
    _nameOffsetX = nameX;
    
    CGFloat realNameW = 22;
    CGFloat realPersonW = 34;
    CGFloat vipW = 24;
    CGFloat authW = 35;
    
    CGFloat maxNickNameWidth = Screen_W - nameX - 34-realNameW-realPersonW-vipW-bgOffsetX*2;
    [superView addSubview:self.nicknameLab];
    [self.nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(imgTopY);
        make.left.equalTo(superView.mas_left).offset(nameX);
        make.height.equalTo(@(26));
        make.right.equalTo(@-80);
//        make.width.mas_lessThanOrEqualTo(maxNickNameWidth);
    }];
    
    // vip标识
    [superView addSubview:self.vipImgView];
    [self.vipImgView mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.centerY.equalTo(self.nicknameLab.mas_centerY);
        make.top.equalTo(self.nicknameLab.mas_bottom).offset(2);
        make.left.equalTo(self.nicknameLab.mas_right).offset(3);
        make.width.mas_equalTo(vipW);
        make.height.mas_equalTo(12);
    }];
    
    //真人认证标识
    [superView addSubview:self.authImgView];
    [self.authImgView mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.centerY.equalTo(self.nicknameLab.mas_centerY);
        make.centerY.equalTo(self.vipImgView.mas_centerY);
       // make.left.equalTo(self.nicknameLab.mas_right).offset(3);
        //make.left.equalTo(self.nicknameLab.mas_left);
        make.left.offset(self.nameOffsetX);
        make.width.mas_equalTo(authW);
        make.height.mas_equalTo(12);
    }];
    
    
    // 置信分icon
    [superView addSubview:self.creditImgV];
    
    [self.creditImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.vipImgView.mas_centerY);
       // make.left.equalTo(self.nicknameLab.mas_left);
        make.left.offset(self.nameOffsetX);
        make.height.mas_equalTo(10);
    }];
    
    // baseinfo
    [superView addSubview:self.baseInfoLab];
    
    [self.baseInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(2);
        make.top.equalTo(self.vipImgView.mas_bottom).mas_offset(2);
        make.left.equalTo(self.nicknameLab.mas_left);
        make.height.mas_equalTo(18);
        make.right.equalTo(self.bgView.mas_right).mas_offset(-66);
    }];
    
    // 签名信息
    [superView addSubview:self.signInfoLab];
    [self.signInfoLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.baseInfoLab.mas_bottom).mas_offset(2);
        make.left.equalTo(self.nicknameLab.mas_left);
        make.height.mas_equalTo(18);
        make.right.equalTo(self.bgView.mas_right).mas_offset(-66);
    }];
    
    // 打招呼
    [superView addSubview:self.greetView];
    [self.greetView mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.bottom.mas_equalTo(-6);
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.height.mas_equalTo(26);
        make.width.mas_equalTo(50);
        make.right.mas_equalTo(-6);
    }];
    
}

// 更新数据
-(void)updateWithType:(GCHomeIndexType)type model:(GCHomeListItemModel *)model
{
    
    if(self.item != model){
        _videoItem = nil;
    }
    _item = model;
    // 昵称贵族红名
    self.nicknameLab.text = model.user.disPlayName;
    self.nicknameLab.textColor = [model.user getRedNameRights] ? UIColor.redColor :GCColor_Text1;
    
    //更新标签UI
    [self updateLabelUI];
    
    // 基本信息
    self.baseInfoLab.text = [self getBaseInfoString:model];
    
    // 签名信息
    if(type == GCHomeIndexTypeNearby){
        self.signInfoLab.text = [self getSignInfoString_NearBy:model];
    }else{
        self.signInfoLab.text = [self getSignInfoString:model];
    }
    
    // 搭讪
    self.greetView.model = model;
    
    // 新人标识
    if([MWCache.user isFemale]){
        self.ntypeBtn.hidden = YES;
    }else{
        self.ntypeBtn.hidden = !model.user.isNew;
    }
   
    
    if(model.onlineItem){
        self.onlineImg.backgroundColor = [model.onlineItem isOnline] ? [UIColor colorWithHexString:@"00c6ab"] :[UIColor colorWithHexString:@"8e8988"] ;
        self.onlineImg.hidden = ![model.onlineItem isOnline];
    }else{
        self.onlineImg.backgroundColor = [UIColor colorWithHexString:@"8e8988"];
        self.onlineImg.hidden = YES;
    }
}

-(void)updateLabelUI
{
    CGFloat spaceX = 3;
    CGFloat realPersonW = 34;
    CGFloat vipW = 24;
    
    CGFloat viewX = spaceX + self.nameOffsetX;
    
    if ([self.item.user getRedNameRights]) {
        self.vipImgView.hidden = NO;

        
        [self.vipImgView mas_updateConstraints:^(MASConstraintMaker *make) {
           // make.left.equalTo(self.nicknameLab.mas_left).offset(viewX);
            make.left.offset(viewX);
        }];
        
        viewX += (vipW+spaceX+10);
    }else{
        self.vipImgView.hidden = YES;
    }
    
    if (self.item.creditIcon.length >0) {
        self.creditImgV.hidden = NO;
        //self.creditImgV.backgroundColor = [UIColor redColor];
       // [self.creditImgV sd_setImageWithURL:[NSURL URLWithString:self.item.creditIcon] placeholderImage:nil];
        
       // self.creditImgV.hidden = YES;
    
        
        WeakSelf(self);
        [self.creditImgV sd_setImageWithURL:[NSURL URLWithString:self.item.creditIcon] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            StrongSelf(self);
            float rate = 1.5;
            if (image && image.size.height >0) {
                rate =  image.size.width/image.size.height;
            }
            CGFloat creditOffsetX = viewX;
            
            
            [self.creditImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.equalTo(self.vipImgView.mas_centerY);
                make.left.offset(creditOffsetX);
                make.height.mas_equalTo(10);
                make.width.equalTo(@(rate*10));
            }];
        }];
        
    
    }else{
        self.creditImgV.hidden = YES;
    }
   
    
}


#pragma mark -- data

/***
 昵称
 年龄|城市|身高|职业|学历|收入（优先级显示前4）
 情感状态|个性签名|距离（优先级显示前2）
 （2）排列缩小，目前的排列更像老人版显示页面
 */
- (NSString *)getBaseInfoString:(GCHomeListItemModel *)model
{
    NSInteger count = 0;
    NSString *baseInfoString = @"";
    NSInteger limitCount = 4;
    // 年龄
    if (model.user.birthDay > 0) {
        NSString *age = [NSDate getAgeWithTimeStap:model.user.birthDay];
        baseInfoString = [NSString stringWithFormat:@"%@岁",age];
        count += 1;
    }
    // 城市
    if (model.user.loc.city.length) {
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,model.user.loc.city];
        }
        else{
            baseInfoString = [NSString stringWithFormat:@"%@",model.user.loc.city];
        }
        count += 1;
    }
    
    //身高
    if (model.user.height > 0) {
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%dcm",baseInfoString,model.user.height];
        }
        else{
            baseInfoString = [NSString stringWithFormat:@"%dcm",model.user.height];
        }
        count += 1;
    }
    
    //职业
    
    if (model.user.profession.length) {
        // 职业
        NSString *profession = model.user.profession;
        profession = [profession gc_getShowProfession];
        if (baseInfoString.length) {
            baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,profession];
        }
        else{
            baseInfoString = [NSString stringWithFormat:@"%@",profession];
        }
        count += 1;
    }
    
    // 学历
    if(count < limitCount){
        NSString *eduString = model.user.getEduStr;
        if(eduString.length && ![eduString isEqualToString:@"无"]){
            if (baseInfoString.length) {
                baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,eduString];
            }
            else{
                baseInfoString = [NSString stringWithFormat:@"%@",eduString];
            }
            count += 1;
        }
    }
    
    // 收入
    if(count < limitCount){
        NSString *incomeString =  model.user.getIncomeStr;
        if(incomeString.length && ![incomeString isEqualToString:@"无"]){
            if (baseInfoString.length) {
                baseInfoString = [NSString stringWithFormat:@"%@｜%@",baseInfoString,incomeString];
            }
            else{
                baseInfoString = [NSString stringWithFormat:@"%@",incomeString];
            }
            count += 1;
        }
    }
    
    return baseInfoString;
    
}


- (NSString *)getSignInfoString_NearBy:(GCHomeListItemModel *)model
{
    //NSInteger count = 0;
    NSString *signInfoString = @"";
    
    // 距离
    if (model.distance > 0) {
        NSString *distanceString = nil;
        if(model.distance > 100*1000){
            distanceString = @"同城";
        }else{
            distanceString = [NSString getDistanceString:model.distance];
        }
        
        if (signInfoString.length) {
            signInfoString = [NSString stringWithFormat:@"%@｜%@",signInfoString,distanceString];
        }
        else{
            signInfoString = [NSString stringWithFormat:@"%@",distanceString];
        }
      
    }
    
    //情感
    if(model.user.emotionStatus != GCEmotionStatusNone ){
        NSString *emotionsString = model.user.getEmotionStr;
        if (signInfoString.length) {
            signInfoString = [NSString stringWithFormat:@"%@｜%@",signInfoString,emotionsString];
        }
        else{
            signInfoString = [NSString stringWithFormat:@"%@",emotionsString];
        }
    }
    
    return signInfoString;
}

- (NSString *)getSignInfoString:(GCHomeListItemModel *)model
{
    NSInteger count = 0;
    NSString *signInfoString = @"";
    
    // 情感状态
    if(model.user.emotionStatus != GCEmotionStatusNone ){
        NSString *emotionsString = model.user.getEmotionStr;
        if (signInfoString.length) {
            signInfoString = [NSString stringWithFormat:@"%@｜%@",signInfoString,emotionsString];
        }
        else{
            signInfoString = [NSString stringWithFormat:@"%@",emotionsString];
        }
        
        count += 1;
    }
    
    //个性签名
    if(model.user.signature.length){
        
        if (signInfoString.length) {
            signInfoString = [NSString stringWithFormat:@"%@｜%@",signInfoString,model.user.signature];
        }
        else{
            signInfoString = [NSString stringWithFormat:@"%@",model.user.signature];
        }
        
        count += 1;
        
    }
    return signInfoString;
}

#pragma mark - getter
- (UIImageView *)creditImgV
{
    if (!_creditImgV) {
        _creditImgV = UIImageView.new;
        _creditImgV.contentMode = UIViewContentModeScaleAspectFit;
        
    }
    return _creditImgV;
}


- (UIView *)bgView
{
    if(!_bgView){
        _bgView = [[UIView alloc] init];
        _bgView.backgroundColor = UIColor.whiteColor;
    }
    return _bgView;
}


/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
       // CGFloat headerImgHeight = 70;
        GCViewRadius(_headerImg, 6);
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _headerImg;
}


- (UIButton *)ntypeBtn {
    if (!_ntypeBtn) {
        _ntypeBtn = [UIButton new];
        [_ntypeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_ntypeBtn setTitle:@"新人" forState:UIControlStateNormal];
        _ntypeBtn.titleLabel.font = GCFont_Semibold(9);
        _ntypeBtn.hidden = YES;
        [_ntypeBtn setBackgroundImage:[QX9_GCBaseHomeTableViewCell_MY7 newSignImage] forState:UIControlStateNormal];
    }
    return _ntypeBtn;
}

- (UILabel *)nicknameLab
{
    if(!_nicknameLab){
        _nicknameLab = UILabel.new;
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(16);
    }
    return _nicknameLab;
}

- (UIImageView *)vipImgView
{
    if(!_vipImgView){
        _vipImgView = UIImageView.new;
        _vipImgView.image = [GCMineModuleService imageNamed:@"vip_label_title"];
    }
    return _vipImgView;
}


- (UIImageView *)authImgView
{
    if (!_authImgView) {
        _authImgView = UIImageView.new;
        _authImgView.image = [GCModuleService imageNamed:@"icon_label_auth"];
    }
    return _authImgView;
}

/** baseInfoLab */
-(UILabel *)baseInfoLab{
    if (!_baseInfoLab) {
        _baseInfoLab = [UILabel new];
        _baseInfoLab.textColor = GCColor_Text3;
        _baseInfoLab.font = GCFont_Regular(11);
    }
    return _baseInfoLab;
}


-(UILabel *)signInfoLab{
    if (!_signInfoLab) {
        _signInfoLab = [UILabel new];
        _signInfoLab.textColor = GCColor_Text3;
        _signInfoLab.font = GCFont_Regular(11);
    }
    return _signInfoLab;
}

// 打招呼
- (QX9_GCHomeListItemGreetView_MY7 *)greetView {
    if (!_greetView) {
        _greetView = [[QX9_GCHomeListItemGreetView_MY7 alloc] init];
        _greetView.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(singleLikeTapAction)];
        [_greetView addGestureRecognizer:singleTap];

    }
    return _greetView;
}

- (UIImageView *)onlineImg
{
    if(!_onlineImg){
        _onlineImg = [UIImageView new];
        _onlineImg.clipsToBounds = YES;
        _onlineImg.layer.cornerRadius = 6;
        _onlineImg.layer.borderColor = UIColor.whiteColor.CGColor;
        _onlineImg.layer.borderWidth = 2;
        _onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
    }
    return _onlineImg;
}

- (AFPlayerView *)playerView
{
    if(!_playerView){
        // 播放器
        _playerView = [AFPlayerView playerViewWithSharePlayer:YES];
        _playerView.userInteractionEnabled = NO;
      //  [self addSubview:_playerView];
    }
    return _playerView;
}

- (AFBrowserVideoItem *)videoItem {
    
    if(!self.item.videoLink || !self.item.videoPhoto){
        return nil;
    }
    
    if (!_videoItem) {
        _videoItem = [AFBrowserVideoItem itemWithVideo:self.item.videoLink coverImage:self.item.videoPhoto duration:0 width:0 height:0];
        _videoItem.loop = YES;
        _videoItem.videoControlEnable = NO;
        _videoItem.playBtnEnable = YES;
        _videoItem.backgroundColor = UIColor.blackColor;
        _videoItem.muteOption = AFPlayerMuteOptionAlways;
        _videoItem.coverContentMode = UIViewContentModeScaleAspectFill;
        //_videoItem.videoContentScale = 1;
        _videoItem.videoGravity = AVLayerVideoGravityResizeAspectFill;
//        if (self.clipStyle == GCVideoClipStyleScaleAspectFill) {
//            _browserItem.videoContentScale = 1;
//        } else {
//            _browserItem.videoGravity = AVLayerVideoGravityResizeAspect;
//        }
    }
    return _videoItem;
}


#pragma mark - 播放视频
- (void)playVideo:(void(^)(NSError *error))completion  {
   
    if(_playerView && _videoItem){
        [_playerView playVideoItem:_videoItem completion:completion];
    }
    
}


#pragma mark - 暂停视频
- (void)pauseVideo {
    if(_playerView){
        [_playerView pause];
    }
}


#pragma mark - actions
// 点击心动/私信
-(void)singleLikeTapAction{
    if(self.greetHandler) self.greetHandler(self.item);
}

#pragma mark - 尺寸

+ (CGFloat)imgTopY
{
    return 10;
}

+ (CGFloat)normalImgH
{
    return 90;
}


@end
