//
//  QX9_GCHomeFirstRechargeView_MY7.m
//  GCMine-GCMine
//
//  Created by Apple on 2023/6/27.
//

#import "QX9_GCHomeFirstRechargeView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCFirstChargeAlertView_MY7.h"
#import "TCYGCApi+Home.h"
#import <QxReportSDK/QXPublic.h>

@interface QX9_GCHomeFirstRechargeView_MY7 ()

@property (nonatomic, strong)UIButton *rechargeBtn;


@end

@implementation QX9_GCHomeFirstRechargeView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if(self){
        self.backgroundColor = [UIColor clearColor];
        [self addSubview:self.rechargeBtn];
        [self.rechargeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        
        //添加手势
        UIPanGestureRecognizer * panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(doMoveAction:)];
        [self addGestureRecognizer:panGestureRecognizer];
    }
    
    return self;
    
}


- (UIButton *)rechargeBtn
{
    if(!_rechargeBtn){
        _rechargeBtn = UIButton.new;
        [_rechargeBtn setImage:[GCHomeModuleService imageNamed:@"home_recharge"] forState:UIControlStateNormal];
        [_rechargeBtn addTarget:self action:@selector(rechargeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rechargeBtn;
}


#pragma mark - actions

- (void)rechargeAction
{
    WeakSelf(self)
    [self.api getFirstRechargeInfo:^(MWResponseModel *response) {
        StrongSelf(self)
        if(!response.isSuccess){
            return;
        }
        
        self.model = (GCRechargeModel *)response.data;
        
        [MWAlerter alertFirstRechargeAlertView:self.model];
      
        
    }];
}



#pragma mark - 手势方法
- (void)doMoveAction:(UIPanGestureRecognizer *)recognizer
{
    
    UIEdgeInsets safeInsets = UIEdgeInsetsMake(0, StatusBar_H, 10, 0);
    UIView *parentView = self.superview;
    
    //1、手势在self.view坐标系中移动的位置
    CGPoint translation = [recognizer translationInView:parentView];
    CGPoint newCenter = CGPointMake(recognizer.view.center.x + translation.x,
                                    recognizer.view.center.y + translation.y);

    //2、限制屏幕范围：
    
    //上边界的限制
    newCenter.y = MAX(recognizer.view.frame.size.height/2 + safeInsets.top, newCenter.y);
    
    //下边界的限制
    newCenter.y = MIN(parentView.frame.size.height - safeInsets.bottom- recognizer.view.frame.size.height/2, newCenter.y);
    
    //左边界的限制
    newCenter.x = MAX(recognizer.view.frame.size.width/2, newCenter.x);
    
     //右边界的限制
    newCenter.x = MIN(parentView.frame.size.width - recognizer.view.frame.size.width/2,newCenter.x);
    
    //设置中心点范围
   // recognizer.view.center = newCenter;
    [self setCenter:newCenter];
    
    //3、将手势坐标点归0、否则会累加
    [recognizer setTranslation:CGPointZero inView:parentView];
    
}

@end
