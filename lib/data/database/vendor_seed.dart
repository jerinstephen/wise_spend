// Offline merchant aliases: local business map, curated spellings and biller names
// from https://paytm.com/recharge-partners . No messages or payment identifiers.
// alias | display name | category | origin
const vendorSeed = r'''
4 112 Miot Hospitals Moun|4 112 Miot Hospitals Moun|Health|map
99 Km Coffee|99 Km Coffee|Food|map
A2A Food And Beverages|A2A Food And Beverages|Food|map
ACT Broadband|ACT Broadband|Bills & Utilities|alias
ACT Digital TV|ACT Digital TV|Bills & Utilities|paytm
ACT Fibernet|ACT Broadband|Bills & Utilities|alias
AIRTEL BILL PAYMENTS|Airtel|Bills & Utilities|alias
ANI Network Broadband|ANI Network Broadband|Bills & Utilities|paytm
AU Small Finance Bank Limited|AU Small Finance Bank Limited|Loans & EMIs|paytm
Aadhar Housing Finance Ltd|Aadhar Housing Finance Ltd|Loans & EMIs|paytm
Aadhiti Fuel Station|Aadhiti Fuel Station|Transport|map
Aavantika Gas Ltd|Aavantika Gas Ltd|Bills & Utilities|paytm
Aavas Financiers Limited|Aavas Financiers Limited|Loans & EMIs|paytm
Achiievers Gold Loan|Achiievers Gold Loan|Loans & EMIs|paytm
Adani Capital Private Limited|Adani Capital Private Limited|Loans & EMIs|paytm
Adani Gas Limited|Adani Gas Limited|Bills & Utilities|paytm
Adani Housing Finance|Adani Housing Finance|Loans & EMIs|paytm
Aditya Birla Capital|Aditya Birla Capital|Loans & EMIs|paytm
Aditya Birla Housing Finance Limited|Aditya Birla Housing Finance Limited|Loans & EMIs|paytm
Aditya Birla Sun Life Insurance|Aditya Birla Sun Life Insurance|Insurance|paytm
Aegon Life Insurance|Aegon Life Insurance|Insurance|paytm
Aeon Credit|Aeon Credit|Loans & EMIs|paytm
Agora Microfinance India Ltd - AMIL|Agora Microfinance India Ltd - AMIL|Loans & EMIs|paytm
Ahmedabad Municipal Corporation|Ahmedabad Municipal Corporation|Bills & Utilities|paytm
Airtel|Airtel|Bills & Utilities|alias
Airtel Broadband|Airtel Broadband|Bills & Utilities|paytm
Airtel Digital TV|Airtel Digital TV|Bills & Utilities|paytm
Airtel Payments Ban|Airtel Payments Ban|Bills & Utilities|map
Airtel Prepaid Recharges|Airtel Prepaid Recharges|Bills & Utilities|map
Airtel19Tnpr|Airtel19Tnpr|Bills & Utilities|map
Airtel66|Airtel66|Bills & Utilities|map
Airtel66P&L|Airtel66P&L|Bills & Utilities|map
Aishwarya Bakery|Aishwarya Bakery|Food|map
Al Sham Bbq Restaurant|Al Sham Bbq Restaurant|Food|map
Al Sham Family Restaurant|Al Sham Family Restaurant|Food|map
Alanganallur Karupatti Coffee Halwa Kadai|Alanganallur Karupatti Coffee Halwa Kadai|Food|map
Alankar Bakery|Alankar Bakery|Food|map
Alliance Broadband|Alliance Broadband|Bills & Utilities|paytm
Altaf Food Court|Altaf Food Court|Food|map
Althaf Food Court|Althaf Food Court|Food|map
Altum Credo Home Finance|Altum Credo Home Finance|Loans & EMIs|paytm
Amazon|Amazon|Shopping|alias
Amazon India|Amazon India|Shopping|map
Amazon Prime|Amazon Prime|Subscriptions|alias
Amazon Seller Services|Amazon Seller Services|Shopping|map
Andhra Restaurant|Andhra Restaurant|Food|map
Annai In Hotel Saravan|Annai In Hotel Saravan|Food|map
Annapurna Finance Private Limited-MFI|Annapurna Finance Private Limited-MFI|Loans & EMIs|paytm
Annapurna Finance Private Limited-MSME|Annapurna Finance Private Limited-MSME|Loans & EMIs|paytm
Apollo Hospitals Enter|Apollo Hospitals Enter|Health|map
Apollo Pharmacies Limi|Apollo Pharmacies Limi|Health|map
Apollo Pharmacies Limit|Apollo Pharmacies Limit|Health|map
Apollo Pharmacy|Apollo Pharmacy|Health|map
Aptus Finance India Private Limited|Aptus Finance India Private Limited|Loans & EMIs|paytm
Aptus Value Housing Finance India Limited|Aptus Value Housing Finance India Limited|Loans & EMIs|paytm
Ar Venture Hospitality|Ar Venture Hospitality|Health|map
Arihant Pharmacy|Arihant Pharmacy|Health|map
Arohan Financial Services Limited|Arohan Financial Services Limited|Loans & EMIs|paytm
Arul Hospital Trichy|Arul Hospital Trichy|Health|map
Arun Hospitals|Arun Hospitals|Health|map
Ascend Capital|Ascend Capital|Loans & EMIs|paytm
Ashok Automobiles|Ashok Automobiles|Shopping|map
Asianet Broadband|Asianet Broadband|Bills & Utilities|paytm
Asianet Digital TV|Asianet Digital TV|Bills & Utilities|paytm
Assam Gas Company Limited|Assam Gas Company Limited|Bills & Utilities|paytm
Ato*Jsk Fuel Station|Ato*Jsk Fuel Station|Transport|map
Avail|Avail|Loans & EMIs|paytm
Avanse Financial Services Ltd|Avanse Financial Services Ltd|Loans & EMIs|paytm
Avenue Food Plaza Pvt Ltd|Avenue Food Plaza Pvt Ltd|Food|map
Aviva Life Insurance|Aviva Life Insurance|Insurance|paytm
Axis Bank Limited - Retail Loan|Axis Bank Limited - Retail Loan|Loans & EMIs|paytm
Axis Bank Limited-Microfinance|Axis Bank Limited-Microfinance|Loans & EMIs|paytm
Axis Finance Limited|Axis Finance Limited|Loans & EMIs|paytm
Ayngaran Coffee|Ayngaran Coffee|Food|map
BERAR Finance Limited|BERAR Finance Limited|Loans & EMIs|paytm
BHARTI AIRTEL LIMITED|Airtel|Bills & Utilities|alias
BSNL|BSNL|Bills & Utilities|alias
BSNL Billdesk|BSNL|Bills & Utilities|alias
BSNL Broadband|BSNL Broadband|Bills & Utilities|paytm
BSNL Landline Corporate Broadband|BSNL Landline Corporate Broadband|Bills & Utilities|paytm
Baid Leasing and Finance|Baid Leasing and Finance|Loans & EMIs|paytm
Bajaj Allianz General Insurance Company|Bajaj Allianz General Insurance Company|Insurance|paytm
Bajaj Allianz Life Insurance|Bajaj Allianz Life Insurance|Insurance|paytm
Bajaj Auto Finance|Bajaj Auto Finance|Loans & EMIs|paytm
Bajaj Finance|Bajaj Finance|Loans & EMIs|alias
Bajaj Finance Limited|Bajaj Finance Limited|Loans & EMIs|paytm
Bajaj Housing Finance|Bajaj Housing Finance|Loans & EMIs|alias
Bajaj Housing Finance Ltd|Bajaj Housing Finance|Loans & EMIs|alias
Bangalore Water Supply and Sewerage Board (BWSSB)|Bangalore Water Supply and Sewerage Board (BWSSB)|Bills & Utilities|paytm
Basappa Fuels|Basappa Fuels|Transport|map
Beamer Food And Bevera|Beamer Food And Bevera|Food|map
Belagavi City Corporation|Belagavi City Corporation|Bills & Utilities|paytm
Bhagyanagar Gas Limited|Bhagyanagar Gas Limited|Bills & Utilities|paytm
Bharat Financial Inclusion Ltd|Bharat Financial Inclusion Ltd|Loans & EMIs|paytm
Bharat Petroleum|Bharat Petroleum|Transport|map
Bharat Petroleum Corpo|Bharat Petroleum Corpo|Transport|map
Bharat Petroleum Corporat|Bharat Petroleum Corporat|Transport|map
Bharti AXA Life Insurance|Bharti AXA Life Insurance|Insurance|paytm
Bhopal Municipal Corporation - Water|Bhopal Municipal Corporation - Water|Bills & Utilities|paytm
Bilaspur Municipal Corporation (Chattisgarh)|Bilaspur Municipal Corporation (Chattisgarh)|Bills & Utilities|paytm
Blinkit|Blinkit|Groceries|map
Bon Fresh Foods Private Limited|Bon Fresh Foods Private Limited|Groceries|map
Burrito Restaurants Private Limited|Burrito Restaurants Private Limited|Food|map
Bussan Auto Finance|Bussan Auto Finance|Loans & EMIs|paytm
Buvaneswarii Fashions|Buvaneswarii Fashions|Shopping|map
Cafe Coffee Day|Cafe Coffee Day|Food|map
Cafe Robusta|Cafe Robusta|Food|map
Canara HSBC OBC Life Insurance|Canara HSBC OBC Life Insurance|Insurance|paytm
Capital Float|Capital Float|Loans & EMIs|paytm
Capri Global Capital Limited|Capri Global Capital Limited|Loans & EMIs|paytm
Capri Global Housing Finance|Capri Global Housing Finance|Loans & EMIs|paytm
Cars24 Financial Services Private Limited|Cars24 Financial Services Private Limited|Loans & EMIs|paytm
Cas*Irctc Eticketing|Cas*Irctc Eticketing|Transport|map
Central U.P. Gas Limited|Central U.P. Gas Limited|Bills & Utilities|paytm
Chaitanya India Fin Credit Pvt Ltd|Chaitanya India Fin Credit Pvt Ltd|Loans & EMIs|paytm
Charotar Gas Sahakari Mandali Ltd|Charotar Gas Sahakari Mandali Ltd|Bills & Utilities|paytm
ChatGPT|ChatGPT|Subscriptions|alias
Cholamandalam|Cholamandalam|Loans & EMIs|paytm
Clix|Clix|Loans & EMIs|paytm
Cloud Cafe|Cloud Cafe|Food|map
Coffee Day Global Limited|Coffee Day Global Limited|Food|map
Comway Broadband|Comway Broadband|Bills & Utilities|paytm
Connect Broadband|Connect Broadband|Bills & Utilities|paytm
Corner Cafe|Corner Cafe|Food|map
Credit Fair|Credit Fair|Loans & EMIs|paytm
Credit Wise Capital|Credit Wise Capital|Loans & EMIs|paytm
CreditAccess Grameen - Microfinance|CreditAccess Grameen - Microfinance|Loans & EMIs|paytm
CreditAccess Grameen - Retail Finance|CreditAccess Grameen - Retail Finance|Loans & EMIs|paytm
Credy|Credy|Loans & EMIs|paytm
Crescent Restaurant|Crescent Restaurant|Food|map
Cube Hospitality Services Private Limited|Cube Hospitality Services Private Limited|Health|map
DCB Bank Loan Repayment|DCB Bank Loan Repayment|Loans & EMIs|paytm
DMI Finance|DMI Finance|Loans & EMIs|paytm
DMI Housing Finance|DMI Housing Finance|Loans & EMIs|paytm
Darjeeling Cafe|Darjeeling Cafe|Food|map
Delhi Development Authority (DDA) - Water|Delhi Development Authority (DDA) - Water|Bills & Utilities|paytm
Delhi Jal Board (DJB)|Delhi Jal Board (DJB)|Bills & Utilities|paytm
Den Broadband|Den Broadband|Bills & Utilities|paytm
Department of Public Health Engineering-Water,Mizoram|Department of Public Health Engineering-Water,Mizoram|Bills & Utilities|paytm
Diet Express Hospitality Service|Diet Express Hospitality Service|Health|map
Digamber Capfin Limited|Digamber Capfin Limited|Loans & EMIs|paytm
Digiway Net Broadband|Digiway Net Broadband|Bills & Utilities|paytm
Dish TV|Dish TV|Bills & Utilities|paytm
District By Zomato|District By Zomato|Food|map
Domino's Pizza|Domino's Pizza|Food|alias
Dosa Cafe|Dosa Cafe|Food|map
Dreamtel Broadband|Dreamtel Broadband|Bills & Utilities|paytm
Durbar Restaurant|Durbar Restaurant|Food|map
Dvara Kshetriya Gramin Financials Private Limited|Dvara Kshetriya Gramin Financials Private Limited|Loans & EMIs|paytm
Easy Home Finance Limited|Easy Home Finance Limited|Loans & EMIs|paytm
Edelweiss Tokio Life Insurance|Edelweiss Tokio Life Insurance|Insurance|paytm
Eduvanz Financing Pvt. Ltd|Eduvanz Financing Pvt. Ltd|Loans & EMIs|paytm
Ess Kay Fincorp Limited|Ess Kay Fincorp Limited|Loans & EMIs|paytm
Excell Broadband|Excell Broadband|Bills & Utilities|paytm
Exide Life Insurance|Exide Life Insurance|Insurance|paytm
Faircent|Faircent|Loans & EMIs|paytm
Fashion Look|Fashion Look|Shopping|map
Fb Foods|Fb Foods|Food|map
Fetosphere Healthcare Llp|Fetosphere Healthcare Llp|Health|map
Fincare Small Finance Bank|Fincare Small Finance Bank|Loans & EMIs|paytm
Fintree Finance|Fintree Finance|Loans & EMIs|paytm
Flash Fibernet Broadband|Flash Fibernet Broadband|Bills & Utilities|paytm
FlexSalary|FlexSalary|Loans & EMIs|paytm
FlexiLoans|FlexiLoans|Loans & EMIs|paytm
Flipkart|Flipkart|Shopping|alias
Flipkart Internet Private|Flipkart Internet Private|Shopping|map
Flipkart Payments|Flipkart Payments|Shopping|map
Food Bites|Food Bites|Food|map
Foxtel Broadband|Foxtel Broadband|Bills & Utilities|paytm
French Village Food Street|French Village Food Street|Food|map
Friends Food Corner|Friends Food Corner|Food|map
Fullerton India Housing Finance Limited|Fullerton India Housing Finance Limited|Loans & EMIs|paytm
Fullerton India credit company limited|Fullerton India credit company limited|Loans & EMIs|paytm
Fusionnet Broadband|Fusionnet Broadband|Bills & Utilities|paytm
Future Generali India General Insurance|Future Generali India General Insurance|Insurance|paytm
Future Generali India Life Insurance|Future Generali India Life Insurance|Insurance|paytm
G S Bakery|G S Bakery|Food|map
G U Financial Services Pvt Ltd|G U Financial Services Pvt Ltd|Loans & EMIs|paytm
GAIL Gas Limited|GAIL Gas Limited|Bills & Utilities|paytm
GBPS Broadband|GBPS Broadband|Bills & Utilities|paytm
GIGANTIC Broadband|GIGANTIC Broadband|Bills & Utilities|paytm
GTPL Broadband|GTPL Broadband|Bills & Utilities|paytm
GTPL Cable TV|GTPL Cable TV|Bills & Utilities|paytm
Galada Parking Services|Galada Parking Services|Transport|map
Gambit Foods|Gambit Foods|Food|map
Ganga Sweets|Ganga Sweets|Food|map
Gem Restaurant Inn|Gem Restaurant Inn|Food|map
Globe Mobiles|Globe Mobiles|Shopping|map
Go Fashion India Ltd|Go Fashion India Ltd|Shopping|map
Google Play|Google Play|Subscriptions|map
Gowrishankar Fuel Stat|Gowrishankar Fuel Stat|Transport|map
Grace Super Market Kol|Grace Super Market Kol|Groceries|map
Grace Supermarket|Grace Supermarket|Groceries|map
Grace Supermarket Kolapakkam|Grace Supermarket Kolapakkam|Groceries|map
Greater Chennai Corporation|Greater Chennai Corporation|Bills & Utilities|paytm
Greater Visakhapatnam Municipal Corporation (GVMC)|Greater Visakhapatnam Municipal Corporation (GVMC)|Bills & Utilities|paytm
Greater Warangal Municipal Corporation|Greater Warangal Municipal Corporation|Bills & Utilities|paytm
Greater Warangal Municipal Corporation - Water|Greater Warangal Municipal Corporation - Water|Bills & Utilities|paytm
Green Gas Limited(GGL)|Green Gas Limited(GGL)|Bills & Utilities|paytm
Gs Sweets And Bakery|Gs Sweets And Bakery|Food|map
Gujarat Gas Limited|Gujarat Gas Limited|Bills & Utilities|paytm
Gwalior Municipal Corporation - Water|Gwalior Municipal Corporation - Water|Bills & Utilities|paytm
HBS Network Broadband|HBS Network Broadband|Bills & Utilities|paytm
HDB Financial Services|HDB Financial Services|Loans & EMIs|paytm
HDFC Bank Ltd|HDFC Bank Ltd|Loans & EMIs|paytm
HDFC Ergo General Insurance|HDFC Ergo General Insurance|Insurance|paytm
HDFC Home Loan|HDFC Home Loan|Loans & EMIs|paytm
HDFC Life Insurance|HDFC Life Insurance|Insurance|paytm
Hardcastle Restaurants Pv|Hardcastle Restaurants Pv|Food|map
Hari Krishna Textiles|Hari Krishna Textiles|Shopping|map
Haryana City Gas - Kapil Chopra Enterprise|Haryana City Gas - Kapil Chopra Enterprise|Bills & Utilities|paytm
Haryana Urban Development Authority|Haryana Urban Development Authority|Bills & Utilities|paytm
Hathway|Hathway|Bills & Utilities|paytm
Hathway Broadband|Hathway Broadband|Bills & Utilities|paytm
Hero FinCorp|Hero FinCorp|Loans & EMIs|paytm
Hiranandani Financial Services Pvt Ltd|Hiranandani Financial Services Pvt Ltd|Loans & EMIs|paytm
Home Credit|Home Credit|Loans & EMIs|paytm
Home First Finance Company India Limited|Home First Finance Company India Limited|Loans & EMIs|paytm
Hotel Akash Bhavan|Hotel Akash Bhavan|Food|map
Hotel Ananda|Hotel Ananda|Food|map
Hotel Deepa|Hotel Deepa|Food|map
Hotel Dravidar 3|Hotel Dravidar 3|Food|map
Hotel Gopal|Hotel Gopal|Food|map
Hotel Gopal Private Limit|Hotel Gopal Private Limit|Food|map
Hotel Gopal Private Limite 7Vvytaak|Hotel Gopal Private Limite 7Vvytaak|Food|map
Hotel Gopal Vegetarian|Hotel Gopal Vegetarian|Food|map
Hotel Grand Coorg|Hotel Grand Coorg|Food|map
Hotel Grand Karaikudi|Hotel Grand Karaikudi|Food|map
Hotel Kumar Arya Nivas|Hotel Kumar Arya Nivas|Food|map
Hotel Pandiyas Karaikudi|Hotel Pandiyas Karaikudi|Food|map
Hotel Prakash|Hotel Prakash|Food|map
Hotel Rainbow|Hotel Rainbow|Food|map
Hotel Saravana B|Hotel Saravana B|Food|map
Hotel Saravana Bhavan|Hotel Saravana Bhavan|Food|map
Hotel Sarkar|Hotel Sarkar|Food|map
Hotel Sonas|Hotel Sonas|Food|map
Hotel Sree Trichy Priv|Hotel Sree Trichy Priv|Food|map
Hotel Sri Pon Vairam F|Hotel Sri Pon Vairam F|Food|map
Hotel Sri Saravana Vilas|Hotel Sri Saravana Vilas|Food|map
Hotel Sri Vairam|Hotel Sri Vairam|Food|map
Hotel Suvaithu Paar|Hotel Suvaithu Paar|Food|map
Hotstar|JioHotstar|Subscriptions|alias
Hubli-Dharwad Municipal Corporation|Hubli-Dharwad Municipal Corporation|Bills & Utilities|paytm
Hungerbox|Hungerbox|Food|map
Hyderabad Metropolitan Water Supply and Sewerage Board (HMWSSB)|Hyderabad Metropolitan Water Supply and Sewerage Board (HMWSSB)|Bills & Utilities|paytm
ICC Network|ICC Network|Bills & Utilities|paytm
ICICI Bank Ltd - Loans|ICICI Bank Ltd - Loans|Loans & EMIs|paytm
ICICI Prudential Life Insurance|ICICI Prudential Life Insurance|Insurance|paytm
IDBI Federal Life Insurance|IDBI Federal Life Insurance|Insurance|paytm
IDFC First Bank Limited|IDFC First Bank Limited|Loans & EMIs|paytm
IIFL Finance Limited|IIFL Finance Limited|Loans & EMIs|paytm
IIFL Home Finance|IIFL Home Finance|Loans & EMIs|paytm
INDUSIND BANK - CFD|INDUSIND BANK - CFD|Loans & EMIs|paytm
INSTALINKS Broadband|INSTALINKS Broadband|Bills & Utilities|paytm
ION Broadband|ION Broadband|Bills & Utilities|paytm
IRM Energy Private Limited|IRM Energy Private Limited|Bills & Utilities|paytm
Iffco Tokio General Insurance|Iffco Tokio General Insurance|Insurance|paytm
Ikaros Food Corp|Ikaros Food Corp|Food|map
InCred|InCred|Loans & EMIs|paytm
InDigital|InDigital|Bills & Utilities|paytm
India Home Loan Limited|India Home Loan Limited|Loans & EMIs|paytm
IndiaFirst Life Insurance|IndiaFirst Life Insurance|Insurance|paytm
Indiabulls Commercial Credit Ltd|Indiabulls Commercial Credit Ltd|Loans & EMIs|paytm
Indiabulls Consumer Finance Limited|Indiabulls Consumer Finance Limited|Loans & EMIs|paytm
Indiabulls Housing Finance Limited|Indiabulls Housing Finance Limited|Loans & EMIs|paytm
Indian Coffee House|Indian Coffee House|Food|map
Indian Oil Coco Mm Nagar|Indian Oil Coco Mm Nagar|Transport|map
Indian Oil-Adani Gas Private Limited|Indian Oil-Adani Gas Private Limited|Bills & Utilities|paytm
Indiashelter Housing Finance|Indiashelter Housing Finance|Loans & EMIs|paytm
Indifi|Indifi|Loans & EMIs|paytm
Indore Municipal Corporation - Water|Indore Municipal Corporation - Water|Bills & Utilities|paytm
Indraprastha Gas Limited|Indraprastha Gas Limited|Bills & Utilities|paytm
Ing*Irctcautope|Ing*Irctcautope|Transport|map
Inox|Inox|Entertainment|map
Instanet Broadband|Instanet Broadband|Bills & Utilities|paytm
Insurance Pp Fss|Insurance Pp Fss|Insurance|map
Irctc|Irctc|Transport|map
Irctc E-Ticketing|Irctc E-Ticketing|Transport|map
Irctc Ipay|Irctc Ipay|Transport|map
Irctc Ipay Eticketing|Irctc Ipay Eticketing|Transport|map
Irctc Ticketing|Irctc Ticketing|Transport|map
Irctc Tourism|Irctc Tourism|Transport|map
Irctc Uts|Irctc Uts|Transport|map
Ishan Netsol Broadband|Ishan Netsol Broadband|Bills & Utilities|paytm
J S K Fuel Stati|J S K Fuel Stati|Transport|map
J2O Barrell Food And Beve|J2O Barrell Food And Beve|Food|map
Jabalpur Municipal Corporation - Water|Jabalpur Municipal Corporation - Water|Bills & Utilities|paytm
Jain Autofin|Jain Autofin|Loans & EMIs|paytm
Jain Motor Finmart|Jain Motor Finmart|Loans & EMIs|paytm
Jalkal Vibhag Nagar Nigam Prayagraj|Jalkal Vibhag Nagar Nigam Prayagraj|Bills & Utilities|paytm
Jana Small Finance Bank|Jana Small Finance Bank|Loans & EMIs|paytm
Janakalyan Financial Services Private Limited|Janakalyan Financial Services Private Limited|Loans & EMIs|paytm
Jeyachandran Textiles|Jeyachandran Textiles|Shopping|map
Jio|Jio|Bills & Utilities|alias
JioFiber|Jio|Bills & Utilities|alias
JioHotstar|JioHotstar|Subscriptions|alias
John Deere Financial India Private Limited|John Deere Financial India Private Limited|Loans & EMIs|paytm
Jsk Fuel Station|Jsk Fuel Station|Transport|map
Jy Mobiles|Jy Mobiles|Shopping|map
K977 Kfc Saklesh|K977 Kfc Saklesh|Food|map
KFC|KFC|Food|alias
KFC SAPPHIRE|KFC|Food|alias
Kabini Foods|Kabini Foods|Food|map
Kadher Bhai Biryani Naval|Kadher Bhai Biryani Naval|Food|map
Kalyan Dombivali Municipal Corporation - Property Tax|Kalyan Dombivali Municipal Corporation - Property Tax|Bills & Utilities|paytm
Kalyan Dombivali Municipal Corporation - Water|Kalyan Dombivali Municipal Corporation - Water|Bills & Utilities|paytm
Kanakadurga Finance Limited|Kanakadurga Finance Limited|Loans & EMIs|paytm
Kanchivaram Cafe|Kanchivaram Cafe|Food|map
Kavi Food|Kavi Food|Food|map
Kerala Water Authority (KWA) - Water|Kerala Water Authority (KWA) - Water|Bills & Utilities|paytm
Kfc Nungambakkam 2|Kfc Nungambakkam 2|Food|map
Kfc Sapphire Cor|Kfc Sapphire Cor|Food|map
Kfc Sapphire Man|Kfc Sapphire Man|Food|map
Kfc Sapphire Manapakka|Kfc Sapphire Manapakka|Food|map
Kfc Sapphire Phoenix M In Chennai|Kfc Sapphire Phoenix M In Chennai|Food|map
Kfc Sapphire Raj|Kfc Sapphire Raj|Food|map
Kfc Sapphire. In Chennai|Kfc Sapphire. In Chennai|Food|map
Kfc Selaiyur|Kfc Selaiyur|Food|map
Kfc Tn Chn Urapakkam 6865|Kfc Tn Chn Urapakkam 6865|Food|map
Kfc Vivara Mall 6860|Kfc Vivara Mall 6860|Food|map
Khush Housing Finance Pvt Ltd|Khush Housing Finance Pvt Ltd|Loans & EMIs|paytm
Kinara Capital|Kinara Capital|Loans & EMIs|paytm
Kissht|Kissht|Loans & EMIs|paytm
Kk Restaurant|Kk Restaurant|Food|map
Kodagu Fuel Station And S|Kodagu Fuel Station And S|Transport|map
Kora Cafe Private Limited|Kora Cafe Private Limited|Food|map
Kora Food Street|Kora Food Street|Food|map
Kosamattam Finance|Kosamattam Finance|Loans & EMIs|paytm
Kotak Life Insurance Company Limited|Kotak Life Insurance Company Limited|Insurance|paytm
Kotak Mahindra Bank Ltd.-Loans|Kotak Mahindra Bank Ltd.-Loans|Loans & EMIs|paytm
Kotak Mahindra Prime Limited|Kotak Mahindra Prime Limited|Loans & EMIs|paytm
Kumaran Coffee Thirumanga|Kumaran Coffee Thirumanga|Food|map
L&T Finance Limited|L&T Finance Limited|Loans & EMIs|paytm
L&T Housing Finance|L&T Housing Finance|Loans & EMIs|paytm
LIC|LIC|Insurance|alias
LIC Housing Finance|LIC Housing Finance|Loans & EMIs|alias
LIC of India Insurance|LIC of India Insurance|Insurance|paytm
LenDenClub|LenDenClub|Loans & EMIs|paytm
Life Insurance Corporation of India|LIC|Insurance|alias
Light Microfinance Private Limited|Light Microfinance Private Limited|Loans & EMIs|paytm
Loan Through Paytm|Loan Through Paytm|Loans & EMIs|paytm
LokSuvidha|LokSuvidha|Loans & EMIs|paytm
Lrs Fuels Kunjit|Lrs Fuels Kunjit|Transport|map
Lucknow Municipal Corporation House Tax|Lucknow Municipal Corporation House Tax|Bills & Utilities|paytm
M Cure Pharmacy|M Cure Pharmacy|Health|map
M S Amruth Pharmacy|M S Amruth Pharmacy|Health|map
M S Hotel Gopal Vegeta|M S Hotel Gopal Vegeta|Food|map
M S M Fuels|M S M Fuels|Transport|map
M/S.Hotel Gopal Vegetarian|M/S.Hotel Gopal Vegetarian|Food|map
MAS Financial Services Limited|MAS Financial Services Limited|Loans & EMIs|paytm
MAS Rural Housing & Mortgage Finance Ltd|MAS Rural Housing & Mortgage Finance Ltd|Loans & EMIs|paytm
MAX Life Insurance|MAX Life Insurance|Insurance|paytm
MC DONALDS|McDonald's|Food|alias
MTNL DOLPHIN|MTNL DOLPHIN|Bills & Utilities|paytm
MTNL Delhi Broadband|MTNL Delhi Broadband|Bills & Utilities|paytm
MTNL Mumbai Broadband|MTNL Mumbai Broadband|Bills & Utilities|paytm
Mach1 Broadband|Mach1 Broadband|Bills & Utilities|paytm
Madha Medicals|Madha Medicals|Health|map
Madha Petroleum|Madha Petroleum|Transport|map
Madhya Pradesh Urban (e-Nagarpalika) - Property Tax|Madhya Pradesh Urban (e-Nagarpalika) - Property Tax|Bills & Utilities|paytm
Madhya Pradesh Urban (e-Nagarpalika) - Water|Madhya Pradesh Urban (e-Nagarpalika) - Water|Bills & Utilities|paytm
Madras Coffee House|Madras Coffee House|Food|map
Madras Coffee House And J|Madras Coffee House And J|Food|map
Magma Fincorp Ltd|Magma Fincorp Ltd|Loans & EMIs|paytm
Magma HDI General Insurance|Magma HDI General Insurance|Insurance|paytm
Mahalakshmi Automobiles|Mahalakshmi Automobiles|Shopping|map
Mahanagar Gas- Mumbai|Mahanagar Gas- Mumbai|Bills & Utilities|paytm
Maharashtra Natural Gas Limited (MNGL)|Maharashtra Natural Gas Limited (MNGL)|Bills & Utilities|paytm
Mahaveer Finance India Limited|Mahaveer Finance India Limited|Loans & EMIs|paytm
Mahindra Home Finance|Mahindra Home Finance|Loans & EMIs|paytm
Manappuram|Manappuram|Loans & EMIs|paytm
Manappuram Finance Limited-Vehicle Loan|Manappuram Finance Limited-Vehicle Loan|Loans & EMIs|paytm
Manasa Food Court|Manasa Food Court|Food|map
Manba Finance Limited|Manba Finance Limited|Loans & EMIs|paytm
Mani S Dum Biryani Pe|Mani S Dum Biryani Pe|Food|map
Mariya Chettinad Hotel Na|Mariya Chettinad Hotel Na|Food|map
Maruthi Veg Restaurant|Maruthi Veg Restaurant|Food|map
Maverick Cafe|Maverick Cafe|Food|map
Max Bupa Health Insurance|Max Bupa Health Insurance|Insurance|paytm
Maxvalue Credits And Investments Ltd|Maxvalue Credits And Investments Ltd|Loans & EMIs|paytm
Med Green Pharmacy|Med Green Pharmacy|Health|map
Megha Gas|Megha Gas|Bills & Utilities|paytm
Meghbela Broadband|Meghbela Broadband|Bills & Utilities|paytm
Messrssriram Medical|Messrssriram Medical|Health|map
Microscan Broadband|Microscan Broadband|Bills & Utilities|paytm
Midland Microfin Ltd|Midland Microfin Ltd|Loans & EMIs|paytm
Mintifi Finserve Private Limited|Mintifi Finserve Private Limited|Loans & EMIs|paytm
Miot Hospitals Private Limited|Miot Hospitals Private Limited|Health|map
Miso Ramen Cafe|Miso Ramen Cafe|Food|map
Mitron Capital|Mitron Capital|Loans & EMIs|paytm
Mnet Broadband|Mnet Broadband|Bills & Utilities|paytm
MoneyTap|MoneyTap|Loans & EMIs|paytm
Monk Cafe|Monk Cafe|Food|map
Motilal Oswal Home Finance Limited|Motilal Oswal Home Finance Limited|Loans & EMIs|paytm
Msw*Dije Foods|Msw*Dije Foods|Food|map
Msw*Superstar Pizza In Chennai|Msw*Superstar Pizza In Chennai|Food|map
Mugg Foods|Mugg Foods|Food|map
Municipal Corporation Chandigarh - Water|Municipal Corporation Chandigarh - Water|Bills & Utilities|paytm
Municipal Corporation Jalandhar- Water|Municipal Corporation Jalandhar- Water|Bills & Utilities|paytm
Municipal Corporation of Amritsar|Municipal Corporation of Amritsar|Bills & Utilities|paytm
Municipal Corporation of Faridabad|Municipal Corporation of Faridabad|Bills & Utilities|paytm
Municipal Corporation of Faridabad -Water|Municipal Corporation of Faridabad -Water|Bills & Utilities|paytm
Municipal Corporation of Gurugram (MCG) -Water|Municipal Corporation of Gurugram (MCG) -Water|Bills & Utilities|paytm
Municipal Corporation of Gurugram - MCG|Municipal Corporation of Gurugram - MCG|Bills & Utilities|paytm
Municipal Corporation of Karnal|Municipal Corporation of Karnal|Bills & Utilities|paytm
Municipal Corporation of Ludhiana -Water|Municipal Corporation of Ludhiana -Water|Bills & Utilities|paytm
Municipal Corporation of Panchkula|Municipal Corporation of Panchkula|Bills & Utilities|paytm
Municipal Corporation of Sonepat|Municipal Corporation of Sonepat|Bills & Utilities|paytm
Muthoot Capital Service Ltd|Muthoot Capital Service Ltd|Loans & EMIs|paytm
Muthoot Finance Ltd|Muthoot Finance Ltd|Loans & EMIs|paytm
Muthoot Fincorp Ltd|Muthoot Fincorp Ltd|Loans & EMIs|paytm
Muthoot Gold Bullion Corporation|Muthoot Gold Bullion Corporation|Loans & EMIs|paytm
Muthoot Microfin Limited|Muthoot Microfin Limited|Loans & EMIs|paytm
My Sweet India Food Pr|My Sweet India Food Pr|Food|map
Mysuru City Corporation|Mysuru City Corporation|Bills & Utilities|paytm
N T K Fuel Agenc|N T K Fuel Agenc|Transport|map
N T K Fuel Agencies|N T K Fuel Agencies|Transport|map
NM Finance|NM Finance|Loans & EMIs|paytm
NXTDigital|NXTDigital|Bills & Utilities|paytm
Nagar Nigam Aligarh|Nagar Nigam Aligarh|Bills & Utilities|paytm
Nagar Nigam Saharanpur|Nagar Nigam Saharanpur|Bills & Utilities|paytm
Nagpur Municipal Corporation- Orange City Water Nagpur|Nagpur Municipal Corporation- Orange City Water Nagpur|Bills & Utilities|paytm
Nandambakkam Petroleum|Nandambakkam Petroleum|Transport|map
Nanded Waghala City Municipal Corporation|Nanded Waghala City Municipal Corporation|Bills & Utilities|paytm
Nanded Waghala City Municipal Corporation -Water|Nanded Waghala City Municipal Corporation -Water|Bills & Utilities|paytm
Naveriya Gas Pvt Ltd|Naveriya Gas Pvt Ltd|Bills & Utilities|paytm
Navmi Foods|Navmi Foods|Food|map
Neev Finance|Neev Finance|Loans & EMIs|paytm
Nellai Karuppatti Coffee|Nellai Karuppatti Coffee|Food|map
Netafim Agricultural Financing Agency Pvt. Ltd|Netafim Agricultural Financing Agency Pvt. Ltd|Loans & EMIs|paytm
Netflix|Netflix|Subscriptions|alias
Netflix Entertainment|Netflix|Subscriptions|alias
Netplus Broadband|Netplus Broadband|Bills & Utilities|paytm
New Cinnamon Food Court|New Cinnamon Food Court|Food|map
New Delhi Municipal Council (NDMC) - Water|New Delhi Municipal Council (NDMC) - Water|Bills & Utilities|paytm
New Jothis Sweets And Bakes|New Jothis Sweets And Bakes|Food|map
New Woodlands Hotel Private Limited|New Woodlands Hotel Private Limited|Food|map
Nextra Broadband|Nextra Broadband|Bills & Utilities|paytm
Nidhilakshmi Finance|Nidhilakshmi Finance|Loans & EMIs|paytm
Nikon|Nikon|Loans & EMIs|paytm
Novelty Finance Ltd|Novelty Finance Ltd|Loans & EMIs|paytm
Ntk Fuel Agencie|Ntk Fuel Agencie|Transport|map
OHMYLOAN|OHMYLOAN|Loans & EMIs|paytm
OMLP2P.COM|OMLP2P.COM|Loans & EMIs|paytm
ONE Broadband|ONE Broadband|Bills & Utilities|paytm
OPENAI *CHATGPT SUBSCR|ChatGPT|Subscriptions|alias
Oh My Cafe|Oh My Cafe|Food|map
Oh My Coffee|Oh My Coffee|Food|map
Orange Retail Finance India Pvt Ltd|Orange Retail Finance India Pvt Ltd|Loans & EMIs|paytm
Oroboro|Oroboro|Loans & EMIs|paytm
Oxyzo Financial Services Pvt Ltd|Oxyzo Financial Services Pvt Ltd|Loans & EMIs|paytm
PNB Housing Finance Ltd|PNB Housing Finance Ltd|Loans & EMIs|paytm
PNB Metlife Insurance|PNB Metlife Insurance|Insurance|paytm
PaisaDukan|PaisaDukan|Loans & EMIs|paytm
Parking 11|Parking 11|Transport|map
Parsons Fuels|Parsons Fuels|Transport|map
Patna Municipal Corporation|Patna Municipal Corporation|Bills & Utilities|paytm
Pcomm *Irctc E-Ticket|Pcomm *Irctc E-Ticket|Transport|map
Pearltri Foods Pvt L|Pearltri Foods Pvt L|Food|map
Perfect Finance|Perfect Finance|Loans & EMIs|paytm
Pho*Phonepe Insurance|Pho*Phonepe Insurance|Insurance|map
Phonepe Insurance|Phonepe Insurance|Insurance|map
Pistachio Cafe|Pistachio Cafe|Food|map
Pita Poc The Food Truck|Pita Poc The Food Truck|Food|map
Pizza Hut|Pizza Hut|Food|alias
Pooja Finelease|Pooja Finelease|Loans & EMIs|paytm
Poorvika Mobiles|Poorvika Mobiles|Shopping|map
Popeyes|Popeyes|Food|alias
Port Blair Municipal Council|Port Blair Municipal Council|Bills & Utilities|paytm
Port Blair Municipal Council - Water|Port Blair Municipal Council - Water|Bills & Utilities|paytm
Porur Medicals|Porur Medicals|Health|map
Potatowala Foods Pri|Potatowala Foods Pri|Food|map
Potatowala Foods Priva|Potatowala Foods Priva|Food|map
Pr Fashions|Pr Fashions|Shopping|map
Praction Network Broadband|Praction Network Broadband|Bills & Utilities|paytm
Pramerica Life Insurance Limited|Pramerica Life Insurance Limited|Insurance|paytm
Prayagraj Nagar Nigam|Prayagraj Nagar Nigam|Bills & Utilities|paytm
Proodle Hospital|Proodle Hospital|Health|map
Ptm*Life Insurance Cor|Ptm*Life Insurance Cor|Insurance|map
Public Health Engineering Department,Haryana|Public Health Engineering Department,Haryana|Bills & Utilities|paytm
Pune Municipal Corporation - Water|Pune Municipal Corporation - Water|Bills & Utilities|paytm
Punjab Municipal Corporation/Council|Punjab Municipal Corporation/Council|Bills & Utilities|paytm
Pvr Inox Limited|Pvr Inox Limited|Entertainment|map
Pvr Limited|Pvr Limited|Entertainment|map
RBL Bank Ltd|RBL Bank Ltd|Loans & EMIs|paytm
Ragavendra Sweets|Ragavendra Sweets|Food|map
Raghav S Mysore Coffee|Raghav S Mysore Coffee|Food|map
Rainbow Hospital|Rainbow Hospital|Health|map
Ramachandra Textiles|Ramachandra Textiles|Shopping|map
Ranchi Municipal Corporation|Ranchi Municipal Corporation|Bills & Utilities|paytm
Raz*Airtel Payments Ba|Raz*Airtel Payments Ba|Bills & Utilities|map
Raz*Redbus|Raz*Redbus|Transport|map
Redbus Bangalore|Redbus Bangalore|Transport|map
Redbus India Private L|Redbus India Private L|Transport|map
Redbus India Private Limi|Redbus India Private Limi|Transport|map
Reliance Digital|Reliance Digital|Shopping|alias
Reliance General Insurance|Reliance General Insurance|Insurance|paytm
Reliance Jio|Jio|Bills & Utilities|alias
Reliance Nippon Life Insurance|Reliance Nippon Life Insurance|Insurance|paytm
Religare Health Insurance|Religare Health Insurance|Insurance|paytm
Restaurant Brand|Restaurant Brand|Food|map
Rithanya Super Market|Rithanya Super Market|Groceries|map
Royal Sundaram General Insurance|Royal Sundaram General Insurance|Insurance|paytm
Rsp*Swiggy|Rsp*Swiggy|Food|map
Rsp*Swiggy Pvt Ltd Foo|Rsp*Swiggy Pvt Ltd Foo|Food|map
Rudram Fuels|Rudram Fuels|Transport|map
Rudram Fuels Pr4|Rudram Fuels Pr4|Transport|map
RupeeRedee|RupeeRedee|Loans & EMIs|paytm
SBFC Finance Pvt Ltd|SBFC Finance Pvt Ltd|Loans & EMIs|paytm
SBI General Insurance Limited|SBI General Insurance Limited|Insurance|paytm
SBI Life Insurance|SBI Life Insurance|Insurance|paytm
SMEcorner|SMEcorner|Loans & EMIs|paytm
SPECTRA Broadband|SPECTRA Broadband|Bills & Utilities|paytm
Sabarmati Gas Limited (SGL)|Sabarmati Gas Limited (SGL)|Bills & Utilities|paytm
Samasta Microfinance Limited|Samasta Microfinance Limited|Loans & EMIs|paytm
Samco Restaurant Anna Nag|Samco Restaurant Anna Nag|Food|map
Santhi Sweets Bakery|Santhi Sweets Bakery|Food|map
Sanwariya Gas Limited|Sanwariya Gas Limited|Bills & Utilities|paytm
Sarala Development & Microfinance Pvt. Ltd|Sarala Development & Microfinance Pvt. Ltd|Loans & EMIs|paytm
Selvi Medicals|Selvi Medicals|Health|map
Sh 48 Food Court|Sh 48 Food Court|Food|map
Shanthi Mas Pharmacy|Shanthi Mas Pharmacy|Health|map
Shara Foods Padappai|Shara Foods Padappai|Food|map
Share Microfin Limited|Share Microfin Limited|Loans & EMIs|paytm
Shivamogga City Corporation|Shivamogga City Corporation|Bills & Utilities|paytm
Shrikhas Food Zone|Shrikhas Food Zone|Food|map
Shriram City Union Finance Limited|Shriram City Union Finance Limited|Loans & EMIs|paytm
Shriram General Insurance|Shriram General Insurance|Insurance|paytm
Shriram Housing Finance|Shriram Housing Finance|Loans & EMIs|paytm
Shriram Life Insurance Co Ltd|Shriram Life Insurance Co Ltd|Insurance|paytm
Shriram Transport Finance|Shriram Transport Finance|Loans & EMIs|paytm
Sikka Broadband|Sikka Broadband|Bills & Utilities|paytm
Silvassa Municipal Council|Silvassa Municipal Council|Bills & Utilities|paytm
Siti Broadband|Siti Broadband|Bills & Utilities|paytm
Snapmint|Snapmint|Loans & EMIs|paytm
Spotify|Spotify|Subscriptions|alias
Spotify India Pvt Ltd|Spotify|Subscriptions|alias
SpotifyIndia|Spotify|Subscriptions|alias
Sri Achyutham Cafe|Sri Achyutham Cafe|Food|map
Sri Hotel Vairam|Sri Hotel Vairam|Food|map
Sri Lakshmi Food|Sri Lakshmi Food|Food|map
Sri Lakshmi Foods|Sri Lakshmi Foods|Food|map
Sri Saraswathi Cafe Tea Coffee And Snacks|Sri Saraswathi Cafe Tea Coffee And Snacks|Food|map
Sri Seenivasa Sweets A|Sri Seenivasa Sweets A|Food|map
Sri Venkateswarq Sweets And Bakery|Sri Venkateswarq Sweets And Bakery|Food|map
Srmc Gr Fl Pharmacy|Srmc Gr Fl Pharmacy|Health|map
Ss Express Cafe 1|Ss Express Cafe 1|Food|map
St Thomas Pharmacy Uni|St Thomas Pharmacy Uni|Health|map
Star Health and Allied Insurance|Star Health and Allied Insurance|Insurance|paytm
Star Union Dai- Ichi Life Insurance|Star Union Dai- Ichi Life Insurance|Insurance|paytm
Starbucks|Starbucks|Food|alias
StuCred|StuCred|Loans & EMIs|paytm
Sub-K|Sub-K|Loans & EMIs|paytm
Sudar Restaurant|Sudar Restaurant|Food|map
Sukabala Foods|Sukabala Foods|Food|map
Sun Direct|Sun Direct|Bills & Utilities|paytm
Surat Municipal Corporation - Water|Surat Municipal Corporation - Water|Bills & Utilities|paytm
Suryoday Small Finance Bank|Suryoday Small Finance Bank|Loans & EMIs|paytm
Susee Foods Food|Susee Foods Food|Food|map
Svatantra Microfin Private Limited|Svatantra Microfin Private Limited|Loans & EMIs|paytm
Svj Food Services|Svj Food Services|Food|map
Svs Bakery|Svs Bakery|Food|map
Swift Net Broadband|Swift Net Broadband|Bills & Utilities|paytm
Swiggy|Swiggy|Food|alias
TANGEDCO|TANGEDCO|Bills & Utilities|alias
TATA AIA Life Insurance|TATA AIA Life Insurance|Insurance|paytm
TNEB|TANGEDCO|Bills & Utilities|alias
TNPDCL|TANGEDCO|Bills & Utilities|alias
TTN Broadband|TTN Broadband|Bills & Utilities|paytm
TVS Credit Services Limited|TVS Credit Services Limited|Loans & EMIs|paytm
Tamilan Mobiles|Tamilan Mobiles|Shopping|map
Tata Capital Financial Services Limited|Tata Capital Financial Services Limited|Loans & EMIs|paytm
Tata Capital Housing Finance Limited|Tata Capital Housing Finance Limited|Loans & EMIs|paytm
Tata Sky|Tata Sky|Bills & Utilities|paytm
Tata Sky Broadband|Tata Sky Broadband|Bills & Utilities|paytm
Tata Tele Broadband|Tata Tele Broadband|Bills & Utilities|paytm
Tds Fuel Agencies Lk|Tds Fuel Agencies Lk|Transport|map
Thaayilpattiyn Krishna Pannaipaal Veg Restaurant|Thaayilpattiyn Krishna Pannaipaal Veg Restaurant|Food|map
Thavusukutti Biryani|Thavusukutti Biryani|Food|map
Thazhayil Nidhi Ltd|Thazhayil Nidhi Ltd|Loans & EMIs|paytm
The Duo Restaurant And St|The Duo Restaurant And St|Food|map
The Oriental Insurance Company|The Oriental Insurance Company|Insurance|paytm
Theobroma Foods Pvt Ltd|Theobroma Foods Pvt Ltd|Food|map
Third Eye Hospital|Third Eye Hospital|Health|map
This Is Tea|This Is Tea|Food|map
Thulir Foods|Thulir Foods|Food|map
Tikona Broadband|Tikona Broadband|Bills & Utilities|paytm
Timbl Broadband|Timbl Broadband|Bills & Utilities|paytm
Tn Chn Ampa Mall Kfc 6751|Tn Chn Ampa Mall Kfc 6751|Food|map
Tn Chn Anna Nagar Kfc 675|Tn Chn Anna Nagar Kfc 675|Food|map
Tn Chn Manapakkam Kfc 6764|Tn Chn Manapakkam Kfc 6764|Food|map
Tn Chn Poonamalle Kfc 677|Tn Chn Poonamalle Kfc 677|Food|map
Tn Kathipara Kfc 6827|Tn Kathipara Kfc 6827|Food|map
Torrent Gas Moradabad Limited|Torrent Gas Moradabad Limited|Bills & Utilities|paytm
Toyota Financial Services|Toyota Financial Services|Loans & EMIs|paytm
Travancore Restaurant|Travancore Restaurant|Food|map
Tribe3|Tribe3|Loans & EMIs|paytm
Tripura Natural Gas|Tripura Natural Gas|Bills & Utilities|paytm
Tsf Food Rkc Counter|Tsf Food Rkc Counter|Food|map
Tsf Food Vamana Counter|Tsf Food Vamana Counter|Food|map
Tumkur City Corporation|Tumkur City Corporation|Bills & Utilities|paytm
Tumkur City Corporation-Water and UGD|Tumkur City Corporation-Water and UGD|Bills & Utilities|paytm
UCN Broadband|UCN Broadband|Bills & Utilities|paytm
UCN TV|UCN TV|Bills & Utilities|paytm
Uber India Systems Private Limited|Uber India Systems Private Limited|Transport|map
Ujjivan Small Finance Bank|Ujjivan Small Finance Bank|Loans & EMIs|paytm
Unique Central Piped Gases Pvt Ltd (UCPGPL)|Unique Central Piped Gases Pvt Ltd (UCPGPL)|Bills & Utilities|paytm
Universal Sompo General Insurance|Universal Sompo General Insurance|Insurance|paytm
Up Money Ltd|Up Money Ltd|Loans & EMIs|paytm
Urban Improvement Trust (UIT) - Bhiwadi|Urban Improvement Trust (UIT) - Bhiwadi|Bills & Utilities|paytm
Uttarakhand Jal Sansthan|Uttarakhand Jal Sansthan|Bills & Utilities|paytm
V2K Foods Beverages|V2K Foods Beverages|Food|map
Vadodara Gas Limited (VGL)|Vadodara Gas Limited (VGL)|Bills & Utilities|paytm
Valasu Cafe|Valasu Cafe|Food|map
Varthana|Varthana|Loans & EMIs|paytm
Vasai Virar City Municipal Corporation|Vasai Virar City Municipal Corporation|Bills & Utilities|paytm
Vastu Housing Finance Corporation Limited|Vastu Housing Finance Corporation Limited|Loans & EMIs|paytm
Vatva Industrial Estate Infrastructure Development Ltd|Vatva Industrial Estate Infrastructure Development Ltd|Bills & Utilities|paytm
Vel Pharmacy|Vel Pharmacy|Health|map
Vfibernet Broadband|Vfibernet Broadband|Bills & Utilities|paytm
Vijayapura City Corporation|Vijayapura City Corporation|Bills & Utilities|paytm
Visakan Foods|Visakan Foods|Food|map
Vistaar Financial services Private Limited|Vistaar Financial services Private Limited|Loans & EMIs|paytm
Vivira Coffeewithprem|Vivira Coffeewithprem|Food|map
Vodafone Idea|Vodafone Idea|Bills & Utilities|paytm
Volkswagen Finance|Volkswagen Finance|Loans & EMIs|paytm
WWW AIRTEL IN|Airtel|Bills & Utilities|alias
WWW AIRTEL IN SI|Airtel|Bills & Utilities|alias
WWW AMAZON IN|Amazon|Shopping|alias
WWW.HOTSTAR.CO|JioHotstar|Subscriptions|alias
WheelsEMI|WheelsEMI|Loans & EMIs|paytm
Wonder Home Finance Ltd|Wonder Home Finance Ltd|Loans & EMIs|paytm
YOU Broadband|YOU Broadband|Bills & Utilities|paytm
Yalis Restaurant|Yalis Restaurant|Food|map
Yes Es Super Market|Yes Es Super Market|Groceries|map
YouTube Premium|YouTube Premium|Subscriptions|alias
Yum Restaurant India Private Limited|Yum Restaurant India Private Limited|Food|map
ZEE5|ZEE5|Subscriptions|alias
ZEEENTPRILT|ZEE5|Subscriptions|alias
ZOMATO LIMITED|Zomato|Food|alias
ZestMoney|ZestMoney|Loans & EMIs|paytm
Ziploan|Ziploan|Loans & EMIs|paytm
Zomato|Zomato|Food|alias
Zomato Internet Priv|Zomato Internet Priv|Food|map
Zomato Ltd|Zomato Ltd|Food|map
Zomato Media Private L|Zomato Media Private L|Food|map
Zomato Media Private Limi|Zomato Media Private Limi|Food|map
Zomato Online Order|Zomato Online Order|Food|map
Zomato Private Limited|Zomato Private Limited|Food|map
d2h|d2h|Bills & Utilities|paytm
i2i Funding|i2i Funding|Loans & EMIs|paytm
''';
