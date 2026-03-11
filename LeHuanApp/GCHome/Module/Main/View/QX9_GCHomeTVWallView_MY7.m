//
//  QX9_GCHomeTVWallView_MY7.m
//  GCHome
//
//  Created by Apple on 2024/2/26.
//

#import "QX9_GCHomeTVWallView_MY7.h"
#import "GCPublic.h"
#import "GYRollingNoticeView.h"
#import "QX9_GCTVWallRollCell_MY7.h"
#import "QX9_GCTVWallModel_MY7.h"
#import "UIView+Gradient.h"

@interface QX9_GCHomeTVWallView_MY7 ()<GYRollingNoticeViewDataSource,GYRollingNoticeViewDelegate>


@property (nonatomic, strong)UIView *container;

@property (nonatomic, strong)GYRollingNoticeView *scrLab;

@property (nonatomic, strong)QX9_GCTVWallModel_MY7 *tvWallModel;


@end

@implementation QX9_GCHomeTVWallView_MY7



- (instancetype)init
{
    self = [super init];
    if (self) {
       // self.backgroundColor = [UIColor blueColor];
        [self setupUI];
    }
    return self;
}


- (void)setupUI
{
    [self addSubview:self.container];
    CGFloat tvWallH = [QX9_GCHomeTVWallView_MY7 tvContainerH];
    CGFloat offsetX = 16;
    CGFloat containerW = Screen_W -offsetX*2;
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.height.equalTo(@(tvWallH));
    }];
    
    UIImageView *bgImgV = UIImageView.new;
    GCViewRadius(bgImgV, 6.0f);
   // bgImgV.contentMode = UIViewContentModeScaleAspectFill;
   // bgImgV.backgroundColor = Color(@"#FFEFEB");
   // bgImgV.image = [UIImage imageNamed:@"home_tv_bg"];
    [self.container addSubview:bgImgV];
    
    [bgImgV mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.edges.equalTo(self.container);
        make.top.offset(0);
        make.centerX.offset(0);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(tvWallH));
    }];
    
    UIColor *color1 = Color(@"#DADFFF");
    UIColor *color2 = Color(@"#D9F4FF");
    
    [bgImgV setupGradientViewLeftRightWithColors:@[color1,color2]];
    
    [self.container addSubview:self.scrLab];
    
    [self.scrLab mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.edges.equalTo(self.container);
        make.top.offset(13);
        make.bottom.offset(-13);
        make.right.offset(0);
        make.left.offset(28);
    }];
}

#pragma mark - getter

- (UIView *)container
{
    if (!_container) {
        _container = UIView.new;
        _container.backgroundColor = [UIColor clearColor];
        /*
        _container.backgroundColor = Color(@"#FFEFEF");
        _container.layer.borderColor = Color(@"#FF445A").CGColor;
        _container.layer.borderWidth = 1.0f;
        GCViewRadius(_container, 6);*/
    }
    return _container;
}


- (GYRollingNoticeView *)scrLab {
    if (!_scrLab) {
        _scrLab = [[GYRollingNoticeView alloc] init];
        _scrLab.backgroundColor = [UIColor clearColor];
       // _scrLab.layer.cornerRadius = 25;
      //  _scrLab.clipsToBounds = YES;
        _scrLab.dataSource = self;
        _scrLab.delegate = self;
        _scrLab.stayInterval = 3;
        _scrLab.animationInterval = 1;
        _scrLab.userInteractionEnabled = YES;
        [_scrLab registerClass:[QX9_GCTVWallRollCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCTVWallRollCell_MY7.class)];
    }
    return _scrLab;
}



- (void)updateWithModel:(QX9_GCTVWallModel_MY7 *)model
{
    _tvWallModel = model;
   
   
    [self.scrLab reloadDataAndStartRoll];
}
#pragma mark - <GYRollingNoticeViewDataSource,GYRollingNoticeViewDelegate>

- (NSInteger)numberOfRowsForRollingNoticeView:(GYRollingNoticeView *)rollingView
{
  
    return self.tvWallModel.list.count;
}

- (GYNoticeViewCell *)rollingNoticeView:(GYRollingNoticeView *)rollingView cellAtIndex:(NSUInteger)index
{
    //return nil;
    QX9_GCTVWallItem_MY7 *item = self.tvWallModel.list[index];
    
    QX9_GCTVWallRollCell_MY7 *cell = [rollingView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCTVWallRollCell_MY7.class)];
    [cell updateCellWithItem:item];
    return cell;
}

- (void)didClickRollingNoticeView:(GYRollingNoticeView *)rollingView forIndex:(NSUInteger)index
{
   

}

+ (CGFloat)tvContainerH
{
    return 52;
}

+ (CGFloat)tvWallH
{
    CGFloat tvContainerH = [self tvContainerH];
    
    
    
    CGFloat height = tvContainerH + 10*2;
    return height;
    
}
@end
