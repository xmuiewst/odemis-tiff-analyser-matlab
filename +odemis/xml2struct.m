function s = xml2struct(xmlFileOrString)
if exist(xmlFileOrString, 'file')
    xmlDoc = xmlread(xmlFileOrString);
else
    xmlDoc = xmlread(string(xmlFileOrString));
end
s = odemis.parseChildNodes(xmlDoc);
end
