//
//  LHMusicRoomViewController.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHMusicRoomViewController.h"
#import "LHRomGiftView.h"
#import "LHRomSendBar.h"
#import "LHRomHeadView.h"
#import "LeHuanApp-Swift.h"
#import "LHRomMessegeTableViewCell.h"

@interface LHMusicRoomViewController ()<UITableViewDelegate,UITableViewDataSource,UIScrollViewDelegate>

@property (weak, nonatomic) IBOutlet LHRomGiftView *LH_Drink1;
@property (weak, nonatomic) IBOutlet LHRomGiftView *LH_Drink2;
@property (weak, nonatomic) IBOutlet LHRomGiftView *LH_Drink3;
@property (weak, nonatomic) IBOutlet LHRomGiftView *LH_Drink4;
@property (weak, nonatomic) IBOutlet LHRomGiftView *LH_Drink5;
@property (weak, nonatomic) IBOutlet LHRomHeadView *romHead;
@property (weak, nonatomic) IBOutlet UITableView *tv;

@property (nonatomic, assign) int romNL;

@property (nonatomic, strong) LHRomSendBar *sendBar;
@property (weak, nonatomic) IBOutlet UIView *lh_liaotian_view;
@property(assign,nonatomic)CGRect keyboardFrame;

@property (nonatomic, strong) NSMutableArray<LHRoomMModel *> *messageArr;

@property (weak, nonatomic) IBOutlet UIImageView *LH_bg;

@property (weak, nonatomic) IBOutlet UIImageView *LH_musicRoombg;

@property (weak, nonatomic) IBOutlet UILabel *nengliangText;

@end

@implementation LHMusicRoomViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self tvUI];
    [self.LH_Drink1 Click:1];
    [self.LH_Drink2 Click:2];
    [self.LH_Drink3 noClick:3];
    [self.LH_Drink4 noClick:4];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardFrameWillChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
    [self.tv registerNib:[UINib nibWithNibName:@"LHRomMessegeTableViewCell" bundle:nil]  forCellReuseIdentifier:@"LHRomMessegeTableViewCell"];
    [self lhmaoAct];
    [self LH_DrinkFunc];
    [self lh_musicIDUI];
    [self lh_rom_play_cd_act];
}

- (void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [[LHMP3VoiceManager instance] playMP3Pause];
}

-(void)lh_musicIDUI{
    int lh_musicID = self.lh_musicID;
    int lh_M = lh_musicID/10;
    int lh_Roo = lh_musicID%10;
    
    self.LH_musicRoombg.img(Str(@"musicRoombg_%zd",(lh_M*lh_Roo+lh_Roo)%6+1));

    self.romHead.cdIMG.img(Str(@"mus_%zd",(lh_M*lh_Roo+lh_Roo)%6+1));//mus_6
    self.romHead.lh_musicID = self.lh_musicID;

    self.romHead.lh_name.str("Tourists who love music");
    self.nengliangText.text = Str(@"crotchet🎵:%zd%",_romNL);
    [self lhmsglistAct];
}

-(void)lhmsglistAct{
    //获取
}

-(void)LH_DrinkFunc{
    self.LH_Drink1.onClick(^(){
        [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        } failure:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        }];
    });
    self.LH_Drink2.onClick(^(){
        [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        } failure:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        }];
    });
    self.LH_Drink3.onClick(^(){
        [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        } failure:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        }];
    });
    self.LH_Drink4.onClick(^(){
        [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        } failure:^(NSInteger code, NSString * _Nonnull msg) {
            NSLog(@"++%@",msg);
        }];
    });
}

-(void)tvUI{
    self.tv.delegate = self;
    self.tv.dataSource = self;
    self.tv.backgroundColor = [UIColor clearColor];
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    if (scrollView == self.tv) {
        [self.view resignFirstResponder];
    }
}

-(NSMutableArray<LHRoomMModel *> *)messageArr{
    if (!_messageArr) {
        _messageArr = [NSMutableArray array];
    }
    return _messageArr;
}

//[self.tv registerNib:[UINib nibWithNibName:<#statements#> bundle:nil]  forCellReuseIdentifier:<#statements#>];
-(int)tableView:(UITableView *)tableView numberOfRowsInSection:(int)section{
    if (self.messageArr.count>0) {
        self.LH_bg.hidden = YES;
    }else{
        self.LH_bg.hidden = NO;
    }
    return self.messageArr.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return self.messageArr[indexPath.row].lh_cellH_;
}

#define cell1 LHRomMessegeTableViewCell
//#define cell2 <#statements#>
//#define cell3 <#statements#>
//#define cell4 <#statements#>
-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    //    if (indexPath.row == 0) {
    cell1 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([cell1 class])];
    cell.model = self.messageArr[indexPath.row];
    return cell;
    //    }
    //    if (indexPath.row == 1) {
    //        cell2 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([cell2 class])];
    //
    //        return cell;
    //    }
    //    if (indexPath.row == 2) {
    //        cell3 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([cell3 class])];
    //
    //        return cell;
    //    }
    //    if (indexPath.row == 3) {
    //        cell4 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass([cell4 class])];
    //
    //        return cell;
    //    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(nonnull NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}


- (IBAction)lh_jubaoAct:(id)sender {
//    [self.view showmsg:@"更多"];
//    let vc:LHMineBotherViewController = LHMineBotherViewController()
//    Global_lh_Current_VC.navigationController?.pushViewController(vc, animated: true)
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
    
    LHMineBotherViewController *lh = [[LHMineBotherViewController alloc]init];
    [Global_lh_Current_VC.navigationController pushViewController:lh animated:YES];
}


- (IBAction)lh_closeAct:(id)sender {
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
    
    [self.navigationController popViewControllerAnimated:YES];
}


- (IBAction)lh_shuohuaAct:(id)sender {
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
    
    [self.sendBar.tf becomeFirstResponder];
    //    [self.view becomeFirstResponder];
}

- (void)faFunc{
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
    
    self.nengliangText.text = Str(@"crotchet🎵:%zd%",_romNL);
    
    NSString *sss = _sendBar.tf.text;
    
    if (sss.length == 0) {
        [self.view showmsg:@"cannot send empty messages"];
        return;
    }
    
    LHRoomMModel *model = [LHRoomMModel new];
//    model.head = MiLoginDefineUserHead;
    model.name = @"Tourists who love music";
    model.userId = LHUserDB.shared.model.lhid;
    model.text = sss;
    [self.messageArr addObject:model];
    [self.tv reloadData];
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.messageArr.count > 0) {
            [self.tv scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.messageArr.count-1 inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
    });
    
}

- (void)keyboardWillHide:(NSNotification *)notification
{
    [self lhchatBoxActHeight:0];
}

- (void)keyboardFrameWillChange:(NSNotification *)notification
{
    self.keyboardFrame = [notification.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    
    [self lhchatBoxActHeight: self.keyboardFrame.size.height+(_sendBar.h-4)];
}

- (void)lhchatBoxActHeight:(CGFloat)height
{
    [UIView animateWithDuration:0.3 animations:^{
        _sendBar.y = fScreenHeight-height;
    }];
}

-(void)lhmaoAct{
    
    //设置UIVisualEffectView
    UIBlurEffect *bff = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];

    UIVisualEffectView *vv = [[UIVisualEffectView alloc]initWithEffect:bff];

    vv.frame = CGRectMake(0, 0,fScreenWidth-16-16-88, fScreenHeight-SafeAreaTopHeight+44-96-SafeAreaBottomHeight-16-5);

    [self.lh_liaotian_view insertSubview:vv atIndex:0];
    
    Global_LH_Windows;

}

-(LHRomSendBar *)sendBar{
    if (!_sendBar) {
        _sendBar = [[[NSBundle mainBundle]loadNibNamed:@"LHRomSendBar" owner:nil options:nil]lastObject];
        _sendBar.frame = CGRectMake(0, fScreenHeight, fScreenWidth, 64);
        _sendBar.btn.onClick(^(){
            [self faFunc];
            _sendBar.tf.text = @"";
            [_sendBar checkFunc];
        });
        [self.view addSubview:_sendBar];
    }
    return _sendBar;
}

-(void)lh_rom_play_cd_act{
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    //默认是顺时针效果，若将fromValue和toValue的值互换，则为逆时针效果
    animation.fromValue = [NSNumber numberWithFloat:0.f];
    animation.toValue = [NSNumber numberWithFloat: M_PI *2];
    animation.duration = 3;
    animation.autoreverses = NO;
    animation.fillMode = kCAFillModeForwards;
    animation.repeatCount = MAXFLOAT; //如果这里想设置成一直自旋转，可以设置为MAXFLOAT，否则设置具体的数值则代表执行多少次
    [self.romHead.CDView.layer addAnimation:animation forKey:nil];
    
    [[LHMP3VoiceManager instance] playMP3Index:self.lh_musicID];
}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
