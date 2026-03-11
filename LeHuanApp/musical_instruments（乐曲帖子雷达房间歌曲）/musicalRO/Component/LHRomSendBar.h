//
//  LHRomSendBar.h
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import <UIKit/UIKit.h>
#import "LeHuanApp-Swift.h"

NS_ASSUME_NONNULL_BEGIN

@interface LHRomSendBar : UIView
@property (weak, nonatomic) IBOutlet UILabel *plabel;
@property (weak, nonatomic) IBOutlet UITextView *tf;
@property (weak, nonatomic) IBOutlet LHUniBtn *btn;

-(void)checkFunc;
@end

NS_ASSUME_NONNULL_END
