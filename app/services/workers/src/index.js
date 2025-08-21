exports.handler=async(e)=>{for(const r of e.Records||[])console.log('Processing message:',r.body);return{statusCode:200}};
