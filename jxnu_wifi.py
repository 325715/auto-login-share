import requests
import time
import re
from encryption.srun_md5 import *
from encryption.srun_sha1 import *
from encryption.srun_base64 import *
from encryption.srun_xencode import *
header={
	'User-Agent':'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/63.0.3239.26 Safari/537.36'
}
init_url="http://202.206.192.121"
get_challenge_api="http://202.206.192.121/cgi-bin/get_challenge"

srun_portal_api="http://202.206.192.121/cgi-bin/srun_portal"
get_info_api="http://202.206.192.121/cgi-bin/rad_user_info?callback=jQuery112406118340540763985_1556004912581&_=1556004912582"
n = '200'
type = '1'
ac_id='1'
enc = "srun_bx1"

def get_chksum():
	chkstr = token+username
	chkstr += token+hmd5
	chkstr += token+ac_id
	chkstr += token+ip
	chkstr += token+n
	chkstr += token+type
	chkstr += token+i
	return chkstr
def get_info():
	info_temp={
		"username":username,
		"password":password,
		"ip":ip,
		"acid":ac_id,
		"enc_ver":enc
	}
	i=re.sub("'",'"',str(info_temp))
	i=re.sub(" ",'',i)
	return i
def init_getip():
	global ip
	init_res=requests.get(init_url,headers=header,timeout=10)
	print("初始化获取ip")
	ip=re.search(r'ip\s*:\s*"([^"]+)"',init_res.text).group(1)
	print("ip:"+ip)
def get_token():
	# print("获取token")
	global token
	get_challenge_params={
		"callback": "jQuery112404953340710317169_"+str(int(time.time()*1000)),
		"username":username,
		"ip":ip,
		"_":int(time.time()*1000),
	}
	get_challenge_res=requests.get(get_challenge_api,params=get_challenge_params,headers=header,timeout=10)
	token=re.search('"challenge":"(.*?)"',get_challenge_res.text).group(1)
	print(get_challenge_res.text)
	print("token为:"+token)
def do_complex_work():
	global i,hmd5,chksum
	i=get_info()
	i="{SRBX1}"+get_base64(get_xencode(i,token))
	hmd5=get_md5(password,token)
	chksum=get_sha1(get_chksum())
	print("所有加密工作已完成")
def login():
	srun_portal_params={
	'callback': 'jQuery11240645308969735664_'+str(int(time.time()*1000)),
	'action':'login',
	'username':username,
	'password':'{MD5}'+hmd5,
	'ac_id':ac_id,
	'ip':ip,
	'chksum':chksum,
	'info':i,
	'n':n,
	'type':type,
	'os':'windows+10',
	'name':'windows',
	'double_stack':'0',
	'_':int(time.time()*1000)
	}
	# print(srun_portal_params)
	srun_portal_res=requests.get(srun_portal_api,params=srun_portal_params,headers=header,timeout=10)
	print(srun_portal_res.text)
def check_online():
	try:
		res = requests.get("https://www.baidu.com", timeout=5)
		if res.status_code == 200:
			return True
	except Exception:
		pass
	try:
		res = requests.get("https://www.qq.com", timeout=5)
		if res.status_code == 200:
			return True
	except Exception:
		pass
	return False

if __name__ == '__main__':
	global username,password
	username="YOUR_USERNAME"
	password="YOUR_PASSWORD"
	print("================ 校园网自动登录守护进程已启动 ================")
	while True:
		try:
			if check_online():
				time.sleep(60)
				continue
			print("检测到外网未联通，开始执行登录流程...")
			init_getip()
			time.sleep(1)
			get_token()
			time.sleep(1)
			do_complex_work()
			time.sleep(1)
			login()
			time.sleep(1) # 等待 1 秒让网关同步在线状态
			res=requests.get(get_info_api,headers=header,timeout=10)
			print(res.text)
			time.sleep(10)
		except Exception as e:
			print(f"连接异常或登录失败：{e}。将在 3 秒后重新尝试...")
			time.sleep(3)