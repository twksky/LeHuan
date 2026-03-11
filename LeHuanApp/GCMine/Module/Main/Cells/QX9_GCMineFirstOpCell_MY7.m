//
//  QX9_GCMineFirstOpCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineFirstOpCell_MY7.h"
#import "GCPublic.h"
#import "MWCache+MemoryAndDisk.h"



@interface QX9_GCMineFirstOpCell_MY7 ()

@property (nonatomic, strong)NSArray *opList;

@end

@implementation QX9_GCMineFirstOpCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setUI];
        
    }
    return self;
}


- (NSArray *)opList
{
    if (!_opList) {
        
        if (MWCache.user.isFemale) {
            
            QX9_GCMineOperationItem_MY7 *firstItem = QX9_GCMineOperationItem_MY7.new;
            firstItem.option = GCMineOption_Surport;
            firstItem.opName = @"在线客服";
            firstItem.imgName = @"mine_icons_surpport";
            
            
            QX9_GCMineOperationItem_MY7 *secondItem = QX9_GCMineOperationItem_MY7.new;
            secondItem.option = GCMineOption_Beauty;
            secondItem.opName = @"美颜";
            secondItem.imgName = @"mmine_beauty";
            
            
//            QX9_GCMineOperationItem_MY7 *thirdItem = QX9_GCMineOperationItem_MY7.new;
//            thirdItem.option = GCMineOption_DayTask;
//            thirdItem.opName = @"任务";
//            thirdItem.imgName = @"mine_icon_task";
            
            
            QX9_GCMineOperationItem_MY7 *fourthItem = QX9_GCMineOperationItem_MY7.new;
            fourthItem.option = GCMineOption_Share;
            fourthItem.opName = @"分享";
            fourthItem.imgName = @"mine_icon_share";
            
//            if([MWCache.user isKai]){
//                if (GCHasShareOperation == 1) {
//                    _opList = @[firstItem,secondItem,thirdItem,fourthItem];
//                }else{
//                    _opList = @[secondItem,secondItem,thirdItem];
//                }
//            }else{
                _opList = @[secondItem,secondItem];
//            }
            
        }else{

//            QX9_GCMineOperationItem_MY7 *firstItem = QX9_GCMineOperationItem_MY7.new;
//            firstItem.option = GCMineOption_Surport;
//            firstItem.opName = @"在线客服";
//            firstItem.imgName = @"mine_icons_surpport";
//            
//            QX9_GCMineOperationItem_MY7 *thirdItem = QX9_GCMineOperationItem_MY7.new;
//            thirdItem.option = GCMineOption_DayTask;
//            thirdItem.opName = @"任务";
//            thirdItem.imgName = @"mine_icon_task";
//            
//            QX9_GCMineOperationItem_MY7 *fourthItem = QX9_GCMineOperationItem_MY7.new;
//            fourthItem.option = GCMineOption_Share;
//            fourthItem.opName = @"分享";
//            fourthItem.imgName = @"mine_icon_share";
//            
//            if([MWCache.user isKai]){
//                if (GCHasShareOperation == 1) {
//                    _opList = @[firstItem,thirdItem,fourthItem];
//                }else{
//                    _opList = @[firstItem,secondItem];
//                }
//            }else{
//                _opList = @[secondItem,thirdItem];
//            }
        }
        
    }
    return _opList;
}

- (void)setUI
{

    CGFloat topY = 5;
    
    CGFloat topLabelY = 0;
    CGFloat labelH =0;
    
    CGFloat img_topY = 11;
    CGFloat imageH = 36;
    CGFloat titleH = 14;
    CGFloat title_bottomY = 20;
    CGFloat offsetX = 14;
    
    CGFloat containerH = topLabelY+labelH+ img_topY + imageH + titleH+title_bottomY;
    CGFloat containerW = (Screen_W - offsetX*2);
    
    
    UIView *copyContainV = UIView.new;
    copyContainV.frame = CGRectMake(offsetX+5, topY+5, containerW-10, containerH-10);
    copyContainV.backgroundColor = UIColor.whiteColor;
    [self.contentView addSubview:copyContainV];
    
    copyContainV.layer.shadowColor = [UIColor colorWithRed:242/255.0 green:242/255.0 blue:242/255.0 alpha:1.0].CGColor;
    
    //copyContainV.layer.shadowColor = [UIColor redColor].CGColor;
    copyContainV.layer.shadowOffset = CGSizeMake(0,0);
    copyContainV.layer.shadowOpacity = 1;
    copyContainV.layer.shadowRadius = 10;
    
    UIView *containerView = UIView.new;
    containerView.backgroundColor = UIColor.whiteColor;
    GCViewRadius(containerView, 16);
    containerView.frame = CGRectMake(offsetX, topY, containerW, containerH);
    [self.contentView addSubview:containerView];
    /*
    [containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];*/
   // containerView.layer.cornerRadius = 16;
    //containerView.
    
   

    
   
   // [containerView roundCornerRadius:@[@16,@16,@16,@16]];
    //[containerView [self.containerV roundCornerRadius:@[@16,@0,@0,@16]];]
    
    //[QX9_GCMineFirstOpCell_MY7 addShadowToView:containerView withOpacity:1 shadowRadius:3 andCornerRadius:16];
   
   // containerView.layer.masksToBounds = YES;
    

    
    
    CGFloat itemsW = (containerW)/self.opList.count;
    
    CGFloat itemsH = img_topY + imageH + titleH + title_bottomY;
    
    for (NSInteger i = 0; i<self.opList.count; i++) {
        
        QX9_GCMineOperationItem_MY7 *opItem = self.opList[i];
        CGFloat itemX =  i*itemsW;
        UIView *itemsView = UIView.new;
        itemsView.backgroundColor = [UIColor whiteColor];
       // itemsView.tag = 9999 + i;
        [containerView addSubview:itemsView];
        [itemsView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(containerView.mas_top).offset(topLabelY);
            make.left.equalTo(containerView.mas_left).offset(itemX);
            make.width.equalTo(@(itemsW));
            make.height.equalTo(@(itemsH));
        }];
        
        [self configItems:itemsView];
        
        UIImageView *imgView = (UIImageView *)[itemsView viewWithTag:100];
        imgView.userInteractionEnabled = YES;
        imgView.image = [UIImage imageNamed:opItem.imgName];
        
        UILabel *desLabel = (UILabel *)[itemsView viewWithTag:101];
        desLabel.text = opItem.opName;
        
        UIButton *btn = UIButton.new;
        btn.tag = 9999 + i;
        
        [itemsView addSubview:btn];
      //  btn.backgroundColor = [UIColor redColor];
        
        
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(itemsView);
        }];
        [btn addTarget:self action:@selector(itemsAction:) forControlEvents:UIControlEventTouchUpInside];
        
       /* UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(itemsAction:)];
        [itemsView addGestureRecognizer:tap];*/
    }
}


- (void)configItems:(UIView *)itemsView
{
    CGFloat img_topY = 10;
    CGFloat itemH = 40;
    
    UIImageView *imgView = UIImageView.new;
    imgView.tag = 100;
    [itemsView addSubview:imgView];
    
    UILabel *desLabel = UILabel.new;
    desLabel.tag = 101;
    desLabel.font = Fnt(10);
    desLabel.textColor = Color(@"#15193B");
    desLabel.textAlignment = NSTextAlignmentCenter;
    [itemsView addSubview:desLabel];
    
    [imgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(itemsView.mas_top).offset(img_topY);
        make.centerX.equalTo(itemsView.mas_centerX);
        make.width.height.equalTo(@(itemH));
    }];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(imgView.mas_bottom).offset(5);
        make.centerX.equalTo(itemsView.mas_centerX);
        make.height.equalTo(@(12));
    }];
    
    
}





#pragma mark - actions

- (void)itemsAction:(UIButton *)btn
{
    NSInteger index = btn.tag - 9999;
    //GCMineOption option = GCMineOption_DayTask;
    QX9_GCMineOperationItem_MY7 *opItem = self.opList[index];
    
    !self.operationHandler ?: self.operationHandler(opItem.option);
    
}





@end
