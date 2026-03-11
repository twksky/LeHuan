//
//  QX9_GCHomeRollChatView_MY7.m
//  GCHome
//
//  Created by Apple on 2023/4/1.
//

#import "QX9_GCHomeRollChatView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GYRollingNoticeView.h"
#import "QX9_GCRollChatCell_MY7.h"

@interface QX9_GCHomeRollChatView_MY7 ()<GYRollingNoticeViewDataSource,GYRollingNoticeViewDelegate>

@property (nonatomic, strong)UIImageView *bgImg;
@property (nonatomic, strong)GYRollingNoticeView *scrLab;

@property (nonatomic , strong)GCUserRollChatModel *rollModel;

/**安全边距，主要是针对有Navbar 以及 tabbar的*/
@property(nonatomic,assign)UIEdgeInsets safeInsets;

@end

@implementation QX9_GCHomeRollChatView_MY7




- (instancetype)init
{
    self = [super init];
    if(self){
        [self configSubviews];
    }
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}



- (void)configSubviews
{
    
    self.safeInsets = UIEdgeInsetsMake(0, StatusBar_H, 10, 0);
    [self addSubview:self.scrLab];
    
    [self.scrLab addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrLab);
    }];
    [self.scrLab sendSubviewToBack:self.bgImg];
    
    [self addDragGesture];
}

- (void)addDragGesture
{
    //添加手势
    UIPanGestureRecognizer * panGestureRecognizer = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(doMoveAction:)];
    [self addGestureRecognizer:panGestureRecognizer];
}

#pragma mark - lazy

- (UIImageView *)bgImg
{
    if(!_bgImg){
        _bgImg = UIImageView.new;
        _bgImg.image =  [GCHomeModuleService imageNamed:@"home_chat_scroll"];
       // _bgImg.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
        //_bgImg.layer.cornerRadius = 25;
        _bgImg.userInteractionEnabled = YES;
    }
    return _bgImg;
}

- (GYRollingNoticeView *)scrLab {
    if (!_scrLab) {
        _scrLab = [[GYRollingNoticeView alloc] initWithFrame:CGRectMake(0, 0, 150, 50)];
        //_scrLab.backgroundColor = [UIColor colorWithWhite:0 alpha:0.3];
        _scrLab.layer.cornerRadius = 25;
        _scrLab.clipsToBounds = YES;
        _scrLab.dataSource = self;
        _scrLab.delegate = self;
        _scrLab.stayInterval = 3;
        _scrLab.animationInterval = 1;
        _scrLab.userInteractionEnabled = YES;
        [_scrLab registerClass:[QX9_GCRollChatCell_MY7 class] forCellReuseIdentifier:@"GCRollChatCell"];
    }
    return _scrLab;
}


#pragma mark - GYRollingNoticeViewDataSource & GYRollingNoticeViewDelegate
- (NSInteger)numberOfRowsForRollingNoticeView:(GYRollingNoticeView *)rollingView
{
   // return 2;
    return self.rollModel.list.count;
}

- (GYNoticeViewCell *)rollingNoticeView:(GYRollingNoticeView *)rollingView cellAtIndex:(NSUInteger)index
{
    //return nil;
    GCUserRollChatItem *item = self.rollModel.list[index];
    
    QX9_GCRollChatCell_MY7 *cell = [rollingView dequeueReusableCellWithIdentifier:@"GCRollChatCell"];
    [cell updateItem:item];
    return cell;
}

- (void)didClickRollingNoticeView:(GYRollingNoticeView *)rollingView forIndex:(NSUInteger)index
{
    GCUserRollChatItem *item = self.rollModel.list[index];
    
    UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:item.userID type:GCConversationTypeChat rollChat:item];
    [self.viewController.navigationController pushViewController:vc animated:YES];

}


- (void)reload:(GCUserRollChatModel *)model
{
    _rollModel = model;
    if(model.interval > 0){
        self.scrLab.stayInterval = model.interval;
    }else{
        self.scrLab.stayInterval = 3;
    }
   
    [self.scrLab reloadDataAndStartRoll];
}



#pragma mark - 手势方法
- (void)doMoveAction:(UIPanGestureRecognizer *)recognizer
{
    
    UIView *parentView = self.superview;
    
    //1、手势在self.view坐标系中移动的位置
    CGPoint translation = [recognizer translationInView:parentView];
    CGPoint newCenter = CGPointMake(recognizer.view.center.x + translation.x,
                                    recognizer.view.center.y + translation.y);

    //2、限制屏幕范围：
    
    //上边界的限制
    newCenter.y = MAX(recognizer.view.frame.size.height/2 + self.safeInsets.top, newCenter.y);
    
    //下边界的限制
    newCenter.y = MIN(parentView.frame.size.height - self.safeInsets.bottom- recognizer.view.frame.size.height/2, newCenter.y);
    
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
