//
//  GCCreateAudioPlayRoomTypeImteView.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/21.
//

#import "QX9_GCCreateAudioPlayRoomTypeImteView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
@interface QX9_GCCreateAudioPlayRoomTypeImteView_MY7()
/* 最底层背景 选中：渐变色；未选：白色透明 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 房间图片 */
@property(nonatomic,strong)UIImageView *roomImg;
/* 房间类型名 */
@property(nonatomic,strong)UILabel *nameLab;
/* 房间类型 */
@property(nonatomic,assign)GCRoomMode roomType;
@end
@implementation QX9_GCCreateAudioPlayRoomTypeImteView_MY7

- (instancetype)initWithRoomType:(GCRoomMode)roomType{
    self = [super init];
    if (self) {
        self.roomType = roomType;
        [self configSubview];
    }
    return self;
}

#pragma mark - data

-(void)setIsSelectStatus:(BOOL)isSelectStatus{
    _isSelectStatus = isSelectStatus;
    if (isSelectStatus) {
        // 背景
        NSArray *colors = @[GCColorFromStringA(@"#F53A67", 0.1),GCColorFromStringA(@"#F53A67", 0.5),GCColorFromStringA(@"#F53A67", 0.7),];
        self.bgImg.image = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(107, 100) cornerRadiusArray:@[@10,@10,@10,@10]];
        // 图片
        self.roomImg.alpha = 1;
        GCViewBorderRadius(self.roomImg, 10, 3, GCColor_Main);
        // 标题
        self.nameLab.textColor = GCColorFromStringA(@"FFFFFF", 0.9);
    }
    else{
        // 背景
        NSArray *colors = @[GCColorFromStringA(@"#FFFFFF", 0.2)];
        self.bgImg.image = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeVertical locations:nil size:CGSizeMake(107, 100) cornerRadiusArray:@[@10,@10,@10,@10]];
        // 图片
        self.roomImg.alpha = 0.2;
        GCViewBorderRadius(self.roomImg, 10, 3, UIColor.clearColor);
        // 标题
        self.nameLab.textColor = GCColorFromStringA(@"FFFFFF", 0.6);
    }
}

#pragma mark - UI

-(void)configSubview{
    // 最底层背景
    [self addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self);
    }];
    // 房间图
    [self addSubview:self.roomImg];
    [self.roomImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self);
    }];
    // 房间名
    [self addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.top.mas_equalTo(16);
        make.height.mas_equalTo(18);
    }];
    
    // 初始数据
    if (self.roomType == GCRoomModeAuction) {
        self.roomImg.image = [GCRoomModuleService imageNamed:@"room_type_paipai"];
        self.nameLab.text = @"关系拍拍";
    }
    else if (self.roomType == GCRoomModeMatchMaking){
        self.roomImg.image = [GCRoomModuleService imageNamed:@"room_type_blind"];
        self.nameLab.text = @"心动交友";
    }
    
}
#pragma mark - lazy

-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
    }
    return _bgImg;
}
-(UIImageView *)roomImg{
    if (!_roomImg) {
        _roomImg = [UIImageView new];
        _roomImg.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _roomImg;
}
-(UILabel *)nameLab{
    if (!_nameLab) {
        _nameLab = [UILabel new];
        _nameLab.textColor = GCColorFromStringA(@"FFFFFF", 0.6);
        _nameLab.font = GCFont_Regular(16);
        _nameLab.textAlignment = 1;
    }
    return _nameLab;
}
@end
